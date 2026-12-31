import { CognitoUser } from '@aws-amplify/auth';
import { WebinarSubscription } from '@/lib/webinars/webinarSubscriptions';

export type DevPortalUser = CognitoUser & {
  readonly username: string;
  readonly attributes: {
    readonly email: string;
    readonly email_verified: boolean;
    readonly family_name: string;
    readonly given_name: string;
    readonly sub: string;
    readonly 'custom:company_type': string;
    readonly 'custom:job_role': string;
    readonly 'custom:mailinglist_accepted': 'true' | 'false';
    readonly 'custom:survey_accepted'?: 'true' | 'false';
    readonly 'custom:webinar_accepted'?: 'true' | 'false';
    readonly 'custom:privacy_accepted': boolean;
    readonly 'custom:user_preferences'?: string;
    readonly 'custom:preferred_language'?: string;
    readonly 'custom:first_login'?: string; // epoch timestamp of first login in seconds
  };
  readonly webinarSubscriptions?: readonly WebinarSubscription[];
  readonly webinarCertificates?: ReadonlyArray<string>;
};

export type UserPreferences = {
  readonly subscribedWebinarSlugs: readonly string[];
  readonly consentModalDismissedAt?: number;
  readonly consentModalDoNotShowAgain?: boolean;
};

export type SignUpUserData = {
  readonly username: string;
  readonly password: string;
  readonly confirmPassword: string;
  readonly firstName: string;
  readonly lastName: string;
  readonly company: string;
  readonly preferredLanguage: string;
  readonly role: string;
  readonly mailinglistAccepted: boolean;
  readonly surveyAccepted: boolean;
};
