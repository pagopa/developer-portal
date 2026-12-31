import type { DevPortalUser, UserPreferences } from '@/lib/auth/user/types';

export const MAX_USER_PREFERENCES_LENGTH = 2048;
const CONSENT_MODAL_SNOOZE_MS = 7 * 24 * 60 * 60 * 1000;

const DEFAULT_USER_PREFERENCES: UserPreferences = {
  subscribedWebinarSlugs: [],
};

// eslint-disable-next-line @typescript-eslint/no-explicit-any
function isUserPreferences(obj: any): obj is UserPreferences {
  return obj?.subscribedWebinarSlugs !== undefined;
}

export function userPreferencesFromAttributes(
  attributes: DevPortalUser['attributes']
): UserPreferences {
  // eslint-disable-next-line functional/no-try-statements
  try {
    const userPreferencesString = attributes['custom:user_preferences'];
    const userPreferences = userPreferencesString
      ? JSON.parse(userPreferencesString)
      : DEFAULT_USER_PREFERENCES;
    const userPreferencesParsed = isUserPreferences(userPreferences)
      ? (userPreferences as UserPreferences)
      : DEFAULT_USER_PREFERENCES;
    return {
      ...userPreferencesParsed,
      subscribedWebinarSlugs:
        userPreferencesParsed.subscribedWebinarSlugs.filter(Boolean),
    };
  } catch {
    return DEFAULT_USER_PREFERENCES;
  }
}

export function serializeUserPreferences(
  userPreferences: UserPreferences
): string | Error {
  const serialized = JSON.stringify(userPreferences);
  if (serialized.length > MAX_USER_PREFERENCES_LENGTH) {
    return new Error(
      `User preferences exceed ${MAX_USER_PREFERENCES_LENGTH} characters`
    );
  }
  return serialized;
}

export function mergeUserPreferencesToAttributes(
  userPreferences: UserPreferences,
  attributes: DevPortalUser['attributes']
): DevPortalUser['attributes'] | Error {
  const serialized = serializeUserPreferences(userPreferences);
  if (serialized instanceof Error) return serialized;
  return {
    ...attributes,
    'custom:user_preferences': serialized,
  };
}

export function shouldShowConsentModal(
  preferences: UserPreferences,
  dismissedInCurrentSession: boolean
): boolean {
  if (preferences.consentModalDoNotShowAgain) {
    return false;
  }
  if (dismissedInCurrentSession) {
    return false;
  }
  if (preferences.consentModalDismissedAt === undefined) {
    return true;
  }

  const elapsedTime = Date.now() - preferences.consentModalDismissedAt;
  return elapsedTime >= CONSENT_MODAL_SNOOZE_MS;
}
export function getConsentModalSessionKey(userId: string): string {
  return `consentModalDismissed-${userId}`;
}
export function isConsentModalDismissedInSession(userId: string): boolean {
  const key = getConsentModalSessionKey(userId);
  return sessionStorage.getItem(key) === 'true';
}
