import mixpanel from 'mixpanel-browser';

export const trackCertificateEvent = (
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
