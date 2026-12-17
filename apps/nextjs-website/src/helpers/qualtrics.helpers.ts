interface QualtricsWindow extends Window {
  readonly QSI?: {
    readonly API?: {
      // eslint-disable-next-line functional/no-return-void
      readonly unload: () => void;
      readonly load: () => PromiseLike<unknown>;
      readonly run: (options?: {
        readonly jsExpressionValues: {
          readonly WebinarCompleted: boolean;
          readonly WebinarIsLive: boolean;
        };
        // eslint-disable-next-line functional/no-return-void
      }) => void;
    };
  };
}

export const triggerWebinarCompleted = async (isLive: boolean) => {
  const api = (window as QualtricsWindow).QSI?.API;

  if (!api) {
    return;
  }

  // eslint-disable-next-line functional/no-expression-statements
  api.unload();
  // eslint-disable-next-line functional/no-expression-statements
  await api.load();
  // eslint-disable-next-line functional/no-expression-statements
  api.run({
    jsExpressionValues: {
      WebinarCompleted: true,
      WebinarIsLive: isLive,
    },
  });
};
