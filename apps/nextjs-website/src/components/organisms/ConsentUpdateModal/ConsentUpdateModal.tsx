'use client';

import { useUser } from '@/helpers/user.helper';
import { useEffect, useState } from 'react';
import {
  userPreferencesFromAttributes,
  isConsentModalDismissedInSession,
  shouldShowConsentModal,
  mergeUserPreferencesToAttributes,
  getConsentModalSessionKey,
} from '@/helpers/userPreferences.helpers';
import { Alert, Snackbar } from '@mui/material';
import { useTranslations } from 'next-intl';
import { browserEnv } from '@/browserConfig';
import ConfirmationModal from '@/components/atoms/ConfirmationModal/ConfirmationModal';

const ConsentUpdateModal = () => {
  const t = useTranslations('profile.agreements.consentUpdateModal');
  const { user, loading, setUserAttributes } = useUser();
  const [isOpen, setIsOpen] = useState(false);
  const [doNotShowAgain, setDoNotShowAgain] = useState(false);
  const [hasError, setHasError] = useState(false);
  const [isSaving, setIsSaving] = useState(false);
  useEffect(() => {
    if (!user || loading) {
      setIsOpen(false);
      return;
    }
    const preferences = userPreferencesFromAttributes(user.attributes);
    const dismissedInCurrentSession = isConsentModalDismissedInSession(
      user.attributes.sub
    );
    setIsOpen(shouldShowConsentModal(preferences, dismissedInCurrentSession));
  }, [user, loading]);
  const handleCheckboxChange = (checked: boolean) => {
    setDoNotShowAgain(checked);
    return null;
  };
  const handleClose = () => {
    if (!user || isSaving) return;
    setHasError(false);
    sessionStorage.setItem(
      getConsentModalSessionKey(user.attributes.sub),
      'true'
    );
    setIsOpen(false);
    const preferences = userPreferencesFromAttributes(user.attributes);
    const updatedPreferences = {
      ...preferences,
      consentModalDoNotShowAgain: doNotShowAgain,
      consentModalDismissedAt: Date.now(),
    };
    const updatedAttributes = mergeUserPreferencesToAttributes(
      updatedPreferences,
      user.attributes
    );
    if (updatedAttributes instanceof Error) {
      setHasError(true);
      return;
    }
    setIsSaving(true);
    setUserAttributes(
      updatedAttributes,
      () => {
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
      <ConfirmationModal
        title={t('title')}
        text={t('description')}
        open={isOpen}
        setOpen={() => {
          handleClose();
          return null;
        }}
        cancelCta={{
          label: t('close'),
          disabled: isSaving,
          onClick: () => {
            handleClose();
            return null;
          },
        }}
        checkboxLabel={t('doNotShowAgain')}
        checked={doNotShowAgain}
        onCheckboxChange={handleCheckboxChange}
      />
    </>
  );
};

export default ConsentUpdateModal;
