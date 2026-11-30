import mixpanel from 'mixpanel-browser';

export const trackCertificateDownloadRequested = (
  webinarId: string,
  webinarName: string
) => {
  // eslint-disable-next-line functional/no-try-statements
  try {
    mixpanel.track('certificate_download_requested', {
      webinar_id: webinarId,
      webinar_name: webinarName,
    });
  } catch {
    // Allow the certificate download to continue if tracking fails.
  }
};
