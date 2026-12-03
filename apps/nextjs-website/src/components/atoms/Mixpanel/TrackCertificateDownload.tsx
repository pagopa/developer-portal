import mixpanel from 'mixpanel-browser';

const trackCertificateEvent = (
  eventName: string,
  webinarId: string,
  webinarName: string
) => {
  // eslint-disable-next-line functional/no-try-statements
  try {
    mixpanel.track(eventName, {
      webinar_id: webinarId,
      webinar_name: webinarName,
    });
  } catch {
    // Mixpanel is not initialized
  }
};

export const trackCertificateDownloadRequested = (
  webinarId: string,
  webinarName: string
) =>
  trackCertificateEvent(
    'certificate_download_requested',
    webinarId,
    webinarName
  );

export const trackCertificateGenerated = (
  webinarId: string,
  webinarName: string
) => trackCertificateEvent('generated_certificated', webinarId, webinarName);
