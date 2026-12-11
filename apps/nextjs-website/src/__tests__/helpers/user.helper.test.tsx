import { act, renderHook, waitFor } from '@testing-library/react';
import { Auth, Hub } from 'aws-amplify';
import { usePathname } from 'next/navigation';
import { UserProvider, useUser } from '@/helpers/user.helper';
import {
  getUserWebinarCertificates,
  getUserWebinarSubscriptions,
} from '@/lib/webinarApi';

jest.mock('@aws-amplify/ui-react', () => ({
  useAuthenticator: () => ({ authStatus: 'authenticated' }),
}));

jest.mock('aws-amplify', () => ({
  Auth: {
    currentAuthenticatedUser: jest.fn(),
    currentUserInfo: jest.fn(),
    signOut: jest.fn(),
  },
  Hub: { listen: jest.fn() },
}));

jest.mock('next/navigation', () => ({ usePathname: jest.fn() }));

jest.mock('@/browserConfig', () => ({
  browserEnv: { config: { isWebinarsEnabled: false } },
}));

jest.mock('@/lib/webinarApi', () => ({
  getUserWebinarSubscriptions: jest.fn().mockResolvedValue([]),
  getUserWebinarCertificates: jest.fn().mockResolvedValue([]),
}));

const authenticatedUser = {
  username: 'test-user',
  attributes: {
    email: 'ada@example.com',
    given_name: 'Ada',
    family_name: 'Lovelace',
  },
};

const startLogout = async () => {
  const view = renderHook(() => useUser(), { wrapper: UserProvider });
  await waitFor(() => expect(view.result.current.user).toBe(authenticatedUser));
  act(() => view.result.current.setIsLoggingOut(true));
  return view;
};

const notifySignOut = () => {
  act(() => {
    const listener = jest.mocked(Hub.listen).mock.calls[0][1];
    expect(listener).toEqual(expect.any(Function));
    if (typeof listener === 'function') {
      listener({
        channel: 'auth',
        payload: { event: 'signOut' },
        source: 'Auth',
        patternInfo: [],
      });
    }
  });
};

beforeEach(() => {
  jest.clearAllMocks();
  jest.mocked(usePathname).mockReturnValue('/it/profile/agreements');
  jest
    .mocked(Auth.currentAuthenticatedUser)
    .mockResolvedValue(authenticatedUser);
  jest.mocked(Auth.currentUserInfo).mockResolvedValue(authenticatedUser);
  jest.mocked(Hub.listen).mockReturnValue(jest.fn());
});

describe('logout loading state', () => {
  it.each([
    '/it/profile/chatbot-history',
    '/it/webinars/example/questions',
    '/profile/chatbot-history',
  ])(
    'keeps protected content covered after sign-out on %s',
    async (pathname) => {
      const view = await startLogout();
      notifySignOut();

      jest.mocked(usePathname).mockReturnValue(pathname);
      view.rerender();

      expect(view.result.current.user).toBeNull();
      expect(view.result.current.isLoggingOut).toBe(true);
    }
  );

  it('clears the flag after sign-out reaches a public page', async () => {
    const view = await startLogout();
    notifySignOut();

    jest.mocked(usePathname).mockReturnValue('/it/');
    view.rerender();

    expect(view.result.current.isLoggingOut).toBe(false);
  });

  it('keeps the flag while sign-out is pending on a public page', async () => {
    const view = await startLogout();

    jest.mocked(usePathname).mockReturnValue('/it/solutions');
    view.rerender();

    expect(view.result.current.isLoggingOut).toBe(true);

    notifySignOut();

    expect(view.result.current.user).toBeNull();
    expect(view.result.current.isLoggingOut).toBe(false);
  });
});

describe('Reload webinar certificates', () => {
  const certificates = [
    {
      webinarid: 'test-webinar',
      minutes_spent_watching: '50',
      webinar_duration_minutes: '60',
      watch_percentage: '83',
      reached_80_percent_at: '2026-12-01 10:00:00 UTC',
      last_viewed_at: '2026-12-01 10:10:00 UTC',
    },
  ];

  const mockGetCertificates = jest.mocked(getUserWebinarCertificates);
  const mockGetSubscriptions = jest.mocked(getUserWebinarSubscriptions);

  beforeEach(() => {
    mockGetCertificates.mockResolvedValue([]);
  });

  it('should reload webinar certificates', async () => {
    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));

    expect(result.current.webinarCertificates).toEqual([]);

    mockGetCertificates.mockResolvedValueOnce(certificates);

    await act(async () => {
      await result.current.reloadWebinarCertificates();
    });

    expect(result.current.webinarCertificates).toEqual(certificates);
    expect(mockGetCertificates).toHaveBeenCalledTimes(2);
  });

  it('should not reload user data or webinar subscriptions', async () => {
    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));
    await act(async () => {
      await result.current.reloadWebinarCertificates();
    });

    expect(mockGetCertificates).toHaveBeenCalledTimes(2);
    expect(mockGetSubscriptions).toHaveBeenCalledTimes(1);
    expect(Auth.currentAuthenticatedUser).toHaveBeenCalledTimes(1);
  });

  it('should handle loading state while reloading certificates', async () => {
    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));

    act(() => {
      result.current.reloadWebinarCertificates();
    });

    expect(result.current.webinarDataLoading).toBe(true);

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));
  });

  it('should preserve existing certificates when reload fails', async () => {
    mockGetCertificates.mockResolvedValueOnce(certificates);

    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));

    mockGetCertificates.mockRejectedValueOnce(
      new Error('Failed to fetch certificates')
    );

    await act(async () => {
      await result.current.reloadWebinarCertificates();
    });

    expect(result.current.webinarCertificates).toEqual(certificates);

    expect(result.current.webinarDataLoading).toBe(false);
  });

  it('should not reload certificates while user data is loading', async () => {
    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    expect(result.current.loading).toBe(true);

    await act(async () => {
      await result.current.reloadWebinarCertificates();
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));

    expect(mockGetCertificates).toHaveBeenCalledTimes(1);
  });

  it('should not reload certificates while webinar data is loading', async () => {
    const { result } = renderHook(() => useUser(), {
      wrapper: UserProvider,
    });

    await waitFor(() => expect(result.current.webinarDataLoading).toBe(false));

    act(() => {
      result.current.reloadWebinarCertificates();
    });

    expect(result.current.webinarDataLoading).toBe(true);

    await act(async () => {
      await result.current.reloadWebinarCertificates();
    });

    expect(mockGetCertificates).toHaveBeenCalledTimes(2);
    expect(result.current.webinarDataLoading).toBe(false);
  });
});
