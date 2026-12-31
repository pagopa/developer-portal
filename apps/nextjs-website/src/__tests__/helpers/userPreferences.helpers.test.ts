import {
  mergeUserPreferencesToAttributes,
  shouldShowConsentModal,
  userPreferencesFromAttributes,
} from '../../helpers/userPreferences.helpers';
import { DevPortalUser, UserPreferences } from '@/lib/auth/user/types';

const existingSlugs = ['webinar-1', 'webinar-2'];

const userPreferences: UserPreferences = {
  subscribedWebinarSlugs: existingSlugs,
};

describe('shouldShowConsentModal', () => {
  const dismissed = {
    ...userPreferences,
    consentModalDismissedAt: Date.parse('2026-12-01T10:00:00Z'),
  };
  const nextEligibleTime = Date.parse('2026-12-08T10:00:00Z');

  beforeEach(() => {
    jest.spyOn(Date, 'now').mockReturnValue(nextEligibleTime);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('shows the modal before the first dismissal', () => {
    expect(shouldShowConsentModal(userPreferences, false)).toBe(true);
  });

  it('keeps the modal hidden one millisecond before seven days', () => {
    jest.mocked(Date.now).mockReturnValue(nextEligibleTime - 1);
    expect(shouldShowConsentModal(dismissed, false)).toBe(false);
  });

  it('shows the modal in a new session exactly seven days later', () => {
    expect(shouldShowConsentModal(dismissed, false)).toBe(true);
  });

  it('restarts the seven-day interval after another dismissal', () => {
    const dismissedAgain = {
      ...dismissed,
      consentModalDismissedAt: nextEligibleTime,
    };
    jest.mocked(Date.now).mockReturnValue(Date.parse('2026-12-09T10:00:00Z'));
    expect(shouldShowConsentModal(dismissedAgain, false)).toBe(false);
    expect(shouldShowConsentModal(dismissed, false)).toBe(true);
  });

  it('respects a dismissal in the current session even after seven days', () => {
    expect(shouldShowConsentModal(dismissed, true)).toBe(false);
  });

  it('respects permanent dismissal in a new session after seven days', () => {
    const optedOut = { ...dismissed, consentModalDoNotShowAgain: true };
    expect(shouldShowConsentModal(optedOut, false)).toBe(false);
  });
});

const attributesWithoutUserPreferences: DevPortalUser['attributes'] = {
  email: 'user@mail.com',
  email_verified: true,
  family_name: 'Family Name',
  given_name: 'Given Name',
  sub: 'string',
  'custom:company_type': 'ente-pubblico',
  'custom:job_role': 'developer',
  'custom:mailinglist_accepted': 'true',
  'custom:survey_accepted': 'false',
  'custom:privacy_accepted': true,
};

const attributes: DevPortalUser['attributes'] = {
  ...attributesWithoutUserPreferences,
  'custom:user_preferences': JSON.stringify(userPreferences),
};

it('should extract UserPreference from user', () => {
  expect(userPreferencesFromAttributes(attributes)).toEqual(userPreferences);
});

it('should extract UserPreference from user with incosistent state', () => {
  const expectedUserPreferences: UserPreferences = {
    subscribedWebinarSlugs: [],
  };
  expect(
    userPreferencesFromAttributes({
      ...attributesWithoutUserPreferences,
      'custom:user_preferences': 'dsdsdfds',
    })
  ).toEqual(expectedUserPreferences);
  expect(
    userPreferencesFromAttributes({
      ...attributesWithoutUserPreferences,
      'custom:user_preferences': undefined,
    })
  ).toEqual(expectedUserPreferences);
  expect(
    userPreferencesFromAttributes({
      ...attributesWithoutUserPreferences,
      'custom:user_preferences': (12345).toString(),
    })
  ).toEqual(expectedUserPreferences);
});

it('should remove null value from UserPreference', () => {
  const expectedUserPreferences: UserPreferences = {
    subscribedWebinarSlugs: [],
  };
  expect(
    userPreferencesFromAttributes({
      ...attributesWithoutUserPreferences,
      'custom:user_preferences': `{"subscribedWebinarSlugs":[null]}`,
    })
  ).toEqual(expectedUserPreferences);
});

it('should covert UserPreference to attributes', () => {
  const userPreferences: UserPreferences = {
    subscribedWebinarSlugs: ['test', 'test2'],
  };
  const newAttributes = {
    ...attributes,
    'custom:user_preferences': JSON.stringify(userPreferences),
  };
  expect(mergeUserPreferencesToAttributes(userPreferences, attributes)).toEqual(
    newAttributes
  );
});
