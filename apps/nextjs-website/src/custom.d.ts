import 'react';
import 'mixpanel-browser';

// The SDK exposes enable(), but its TypeScript declarations omit it.
declare module 'mixpanel-browser' {
  interface Mixpanel {
    // eslint-disable-next-line functional/no-return-void
    readonly enable: (events?: ReadonlyArray<string>) => void;
  }
}

declare global {
  namespace JSX {
    interface IntrinsicElements {
      readonly 'rapi-doc': React.HTMLAttributes<HTMLElement> &
        Record<string, unknown>;
    }
  }
}
