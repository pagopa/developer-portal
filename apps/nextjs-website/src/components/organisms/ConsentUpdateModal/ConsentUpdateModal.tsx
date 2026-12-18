'use client';

import { useUser } from '@/helpers/user.helper';
import { useEffect, useState } from 'react';
import {
  userPreferencesFromAttributes,
  isConsentModalDismissedInSession,
  shouldShowConsentModal,
  serializeUserPreferences,
  getConsentModalSessionKey,
} from '@/helpers/userPreferences.helpers';
import {
  Alert,
  Box,
  Button,
  Dialog,
  Snackbar,
  Stack,
  Typography,
} from '@mui/material';
import Image from 'next/image';
import { useTranslations } from 'next-intl';
import { browserEnv } from '@/browserConfig';

const ConsentUpdateModal = () => {
  const t = useTranslations('profile.agreements.consentUpdateModal');
  const { user, loading, setUserAttributes } = useUser();
  const [isOpen, setIsOpen] = useState(false);
  const [hasError, setHasError] = useState(false);
  const [isSaving, setIsSaving] = useState(false);
  const canDismissPermanently =
    user !== null &&
    userPreferencesFromAttributes(user.attributes).consentModalDismissedAt !==
      undefined;

  useEffect(() => {
    if (
      !user ||
      loading ||
      (user.attributes['custom:survey_accepted'] === 'true' &&
        user.attributes['custom:webinar_accepted'] === 'true')
    ) {
      setIsOpen(false);
      return;
    }
    const preferences = userPreferencesFromAttributes(user.attributes);
    const dismissedInCurrentSession = isConsentModalDismissedInSession(
      user.attributes.sub
    );
    setIsOpen(shouldShowConsentModal(preferences, dismissedInCurrentSession));
  }, [user, loading]);

  const handleAction = (action: 'save' | 'dismiss' | 'snooze') => {
    if (!user || isSaving) return;
    setHasError(false);
    const closeForSession = () => {
      sessionStorage.setItem(
        getConsentModalSessionKey(user.attributes.sub),
        'true'
      );
      setIsOpen(false);
    };
    if (action !== 'save') closeForSession();
    const preferences = userPreferencesFromAttributes(user.attributes);
    const updatedPreferences = {
      ...preferences,
      consentModalDoNotShowAgain:
        action === 'save' || (action === 'dismiss' && canDismissPermanently),
      consentModalDismissedAt: Date.now(),
    };
    const serialized = serializeUserPreferences(updatedPreferences);
    if (serialized instanceof Error) {
      setHasError(true);
      return;
    }
    setIsSaving(true);
    // Send only the affected attributes to avoid overwriting profile changes made in another tab.
    setUserAttributes(
      {
        'custom:user_preferences': serialized,
        ...(action === 'save' && {
          'custom:survey_accepted': 'true',
          'custom:webinar_accepted': 'true',
        }),
      },
      () => {
        if (action === 'save') closeForSession();
        setIsSaving(false);
        return null;
      },
      () => {
        setIsSaving(false);
        setHasError(true);
        return null;
      }
    );
  };
  return (
    <>
      <Snackbar
        open={hasError}
        autoHideDuration={browserEnv.config.snackbarAutoHideDurationMs}
        onClose={() => setHasError(false)}
      >
        <Alert severity='error'>{t('error')}</Alert>
      </Snackbar>
      <Dialog
        open={isOpen}
        disableEscapeKeyDown
        aria-labelledby='consent-title'
        aria-describedby='consent-description'
        maxWidth={false}
        BackdropProps={{ sx: { backgroundColor: 'rgba(0,0,0,0.28)' } }}
        PaperProps={{
          sx: {
            width: 'calc(100% - 48px)',
            maxWidth: '616px',
            m: '24px',
            maxHeight: 'calc(100% - 48px)',
            borderRadius: '16px',
            boxShadow: 'none',
            textAlign: 'center',
            px: { xs: '24px', sm: '40px' },
            py: { xs: '28px', sm: '40px' },
            color: 'common.black',
            fontSize: '14px',
            letterSpacing: 0,
            lineHeight: 1.5,
            '& strong': { fontWeight: 600 },
          },
        }}
      >
        <Typography
          id='consent-title'
          component='h2'
          sx={{
            color: 'text.primary',
            fontWeight: 600,
            fontSize: { xs: 24, sm: 28 },
            lineHeight: '1.2',
          }}
        >
          {t('title')}
        </Typography>
        <Box id='consent-description' sx={{ mt: '12px' }}>
          {t.rich('description', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
          <div>{t('profileHint')}</div>
        </Box>
        <Stack
          direction={{ xs: 'column', sm: 'row' }}
          sx={{
            gap: { xs: '16px', sm: '32px' },
            mt: { xs: '24px', sm: '30px' },
            lineHeight: '17px',
          }}
        >
          {[
            {
              icon: '/icons/consentSurvey.svg',
              iconWidth: 22,
              title: t('surveyTitle'),
              description: t('surveyDescription'),
            },
            {
              icon: '/icons/consentCertificate.svg',
              iconWidth: 32,
              title: t('webinarTitle'),
              description: t('webinarDescription'),
            },
          ].map(({ icon, iconWidth, title, description }) => (
            <Box key={title} sx={{ flex: 1 }}>
              <Image
                src={icon}
                alt=''
                width={iconWidth}
                height={28}
                style={{ display: 'block', margin: '0 auto' }}
              />
              <Box
                component='h3'
                sx={{
                  fontSize: 'inherit',
                  fontWeight: 600,
                  mt: '6px',
                  mb: '8px',
                }}
              >
                {title}
              </Box>
              {description}
            </Box>
          ))}
        </Stack>
        <Stack
          sx={{
            width: '100%',
            maxWidth: '320px',
            mx: 'auto',
            mt: { xs: '24px', sm: '72px' },
            gap: '8px',
            '& .MuiButton-root': {
              height: 'auto',
              minHeight: { xs: '48px', sm: '40px' },
              px: '8px',
              fontSize: 16,
              fontWeight: 700,
              textTransform: 'none',
            },
          }}
        >
          <Button
            variant='contained'
            disabled={isSaving}
            onClick={() => handleAction('save')}
          >
            {t('save')}
          </Button>
          <Button
            disabled={isSaving}
            onClick={() =>
              handleAction(canDismissPermanently ? 'dismiss' : 'snooze')
            }
          >
            {canDismissPermanently
              ? t('doNotShowAgain')
              : t('continueWithoutUpdating')}
          </Button>
        </Stack>
      </Dialog>
    </>
  );
};

export default ConsentUpdateModal;
