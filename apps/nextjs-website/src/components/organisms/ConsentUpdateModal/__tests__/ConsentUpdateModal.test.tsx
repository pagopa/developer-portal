import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import Wrapper from '@/__tests__/components/Wrapper';
import messages from '@/messages/it.json';
import ConsentUpdateModal from '../ConsentUpdateModal';

const mockUseUser = jest.fn();
jest.mock('@/helpers/user.helper', () => ({ useUser: () => mockUseUser() }));

const setUserAttributes = jest.fn();
const labels = messages.profile.agreements.consentUpdateModal;

function mockConsents(survey: boolean, webinar: boolean, dismissedAt?: number) {
  mockUseUser.mockReturnValue({
    user: {
      attributes: {
        sub: 'test-user',
        email: 'user@example.com',
        'custom:user_preferences': JSON.stringify({
          subscribedWebinarSlugs: ['webinar-1'],
          consentModalDismissedAt: dismissedAt,
        }),
        'custom:survey_accepted': String(survey),
        'custom:webinar_accepted': String(webinar),
      },
    },
    loading: false,
    setUserAttributes,
  });
}

beforeEach(() => {
  jest.clearAllMocks();
  sessionStorage.clear();
});

it.each([
  { label: labels.continueWithoutUpdating, permanent: false, save: false },
  { label: labels.doNotShowAgain, permanent: true, save: false },
  { label: labels.save, permanent: true, save: true },
])(
  'sends only the attributes affected by "$label"',
  ({ label, permanent, save }) => {
    mockConsents(false, false, label === labels.doNotShowAgain ? 1 : undefined);
    render(<ConsentUpdateModal />, { wrapper: Wrapper });
    fireEvent.click(screen.getByRole('button', { name: label }));
    expect(setUserAttributes).toHaveBeenCalledTimes(1);
    const [payload] = setUserAttributes.mock.calls[0];
    expect(payload).toStrictEqual({
      'custom:user_preferences': expect.any(String),
      ...(save && {
        'custom:survey_accepted': 'true',
        'custom:webinar_accepted': 'true',
      }),
    });
    expect(JSON.parse(payload['custom:user_preferences'])).toEqual({
      subscribedWebinarSlugs: ['webinar-1'],
      consentModalDoNotShowAgain: permanent,
      consentModalDismissedAt: expect.any(Number),
    });
  }
);

it('skips the reminder when both consents are already active', () => {
  mockConsents(true, true);
  render(<ConsentUpdateModal />, { wrapper: Wrapper });
  expect(screen.queryByRole('dialog')).toBeNull();
  expect(setUserAttributes).not.toHaveBeenCalled();
});

it.each([
  [true, false],
  [false, true],
])(
  'closes after a profile update grants the missing consent (survey=%s, webinar=%s)',
  async (survey, webinar) => {
    mockConsents(survey, webinar);
    const { rerender } = render(<ConsentUpdateModal />, { wrapper: Wrapper });
    expect(screen.getByRole('dialog')).toBeInTheDocument();
    mockConsents(true, true);
    rerender(<ConsentUpdateModal />);
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull());
    expect(setUserAttributes).not.toHaveBeenCalled();
  }
);

it('ignores Escape and outside clicks until the user chooses a button', () => {
  mockConsents(false, false);
  render(<ConsentUpdateModal />, { wrapper: Wrapper });
  const dialog = screen.getByRole('dialog');
  fireEvent.keyDown(dialog, { key: 'Escape' });
  const outside = dialog.parentElement as HTMLElement;
  fireEvent.mouseDown(outside);
  fireEvent.click(outside);
  expect(setUserAttributes).not.toHaveBeenCalled();
  expect(sessionStorage.length).toBe(0);
  fireEvent.click(
    screen.getByRole('button', { name: labels.continueWithoutUpdating })
  );
  expect(setUserAttributes).toHaveBeenCalledTimes(1);
});
