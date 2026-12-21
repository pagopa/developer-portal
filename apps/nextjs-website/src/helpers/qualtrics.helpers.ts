import type { Webinar } from '@/lib/webinars/types';

interface QualtricsWindow extends Window {
  // eslint-disable-next-line functional/prefer-readonly-type
  qualtricsEmbeddedData?: Record<string, string>;
  readonly QSI?: {
    readonly API?: {
      // eslint-disable-next-line functional/no-return-void
      readonly unload: () => void;
      readonly load: () => PromiseLike<unknown>;
      readonly run: (options?: {
        readonly jsExpressionValues: {
          readonly WebinarCompleted: boolean;
        };
        // eslint-disable-next-line functional/no-return-void
      }) => void;
    };
  };
}

export const triggerWebinarCompleted = async (
  webinar: Webinar,
  isLive: boolean
) => {
  const qualtricsWindow = window as QualtricsWindow;
  const api = qualtricsWindow.QSI?.API;

  if (!api) {
    return;
  }

  // eslint-disable-next-line functional/no-try-statements
  try {
    // eslint-disable-next-line functional/immutable-data, functional/no-expression-statements
    qualtricsWindow.qualtricsEmbeddedData = {
      ...qualtricsWindow.qualtricsEmbeddedData,
      WebinarName: webinar.title,
      ...(webinar.tag && {
        WebinarType: webinar.tag.name,
      }),
      WebinarFormat: isLive ? 'Live' : 'On-Demand',
    };

    // // eslint-disable-next-line functional/no-expression-statements
    // api.unload();
    // // eslint-disable-next-line functional/no-expression-statements
    // await api.load();
    // eslint-disable-next-line functional/no-expression-statements
    api.run({
      jsExpressionValues: {
        WebinarCompleted: true,
      },
    });
  } catch (error) {
    // eslint-disable-next-line functional/no-expression-statements
    console.error('Failed to trigger webinar completion survey', error);
  }
};
