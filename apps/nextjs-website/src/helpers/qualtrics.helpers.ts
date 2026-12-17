interface QualtricsWindow extends Window {
  readonly QSI?: {
    readonly API?: {
      readonly Events: {
        // eslint-disable-next-line functional/no-return-void
        readonly increment: (eventName: string) => void;
      };
      // eslint-disable-next-line functional/no-return-void
      readonly unload: () => void;
      readonly load: () => PromiseLike<unknown>;
      // eslint-disable-next-line functional/no-return-void
      readonly run: () => void;
    };
  };
}

export const triggerWebinarCompleted = async () => {
  const api = (window as QualtricsWindow).QSI?.API;

  if (!api) {
    return;
  }

  // eslint-disable-next-line functional/no-expression-statements
  api.Events.increment('WebinarCompleted');
  // eslint-disable-next-line functional/no-expression-statements
  api.unload();
  // eslint-disable-next-line functional/no-expression-statements
  await api.load();
  // eslint-disable-next-line functional/no-expression-statements
  api.run();
};
