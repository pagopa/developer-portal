import { Metadata } from 'next';
import 'swiper/css';
import 'swiper/css/navigation';
import 'swiper/css/pagination';
import '@/styles/globals.css';
import ThemeRegistry from '../ThemeRegistry';
import {
  getProducts,
  getSolutionListPage,
  getVisibleInListWebinars,
  getWebinars,
} from '@/lib/api';
import SiteFooter from '@/components/atoms/SiteFooter/SiteFooter';
import SiteHeader from '@/components/molecules/SiteHeader/SiteHeader';
import { notFound } from 'next/navigation';
import AuthProvider from '@/components/organisms/Auth/AuthProvider';
import CookieBannerScript from '@/components/atoms/CookieBannerScript/CookieBannerScript';
import BodyWrapper from '@/components/atoms/BodyWrapper/BodyWrapper';
import { Titillium_Web } from 'next/font/google';
import NextIntlContext from '@/components/atoms/NextIntlContext/NextIntlContext';
import ChatbotProvider from '@/components/organisms/ChatbotProvider/ChatbotProvider';
import { ErrorBoundary } from 'next/dist/client/components/error-boundary';
import Error from './error';
import { Box } from '@mui/material';
import QualtricsIntercept from '../../components/atoms/QualtricsIntercept/QualtricsIntercept';
import MixpanelInit from '@/components/atoms/Mixpanel/MixpanelInit';
import { UserProvider } from '@/helpers/user.helper';
import { browserEnv } from '@/browserConfig';
import ConsentUpdateModal from '@/components/organisms/ConsentUpdateModal/ConsentUpdateModal';

const {
  baseUrl,
  isProduction,
  useNewCookie,
  cookieDomainScript,
  cookieScriptUrl,
  isChatbotActive,
  SITE_HEADER_HEIGHT,
  qualtricsFeatureFlag,
  mixpanelApiHost,
  mixpanelToken,
} = browserEnv.config;

const titilliumWeb = Titillium_Web({
  fallback: ['serif'],
  subsets: ['latin'],
  style: 'normal',
  variable: '--font-titillium-web',
  weight: ['400', '600', '700'],
});

export const metadata: Metadata = {
  metadataBase: new URL(baseUrl),
};

export default async function RootLayout({
  // Layouts must accept a children prop.
  // This will be populated with nested layouts or pages
  children,
  params,
}: {
  children: React.ReactNode;
  params: Promise<{ locale: string }>;
}) {
  const { locale } = await params;
  const products = [
    ...(await getProducts(locale)).filter((product) => product.isVisible),
  ];
  const webinars = {
    it: await getWebinars('it'),
    en: await getWebinars('en'),
  };

  const shouldShowLinkToSolutions = await getSolutionListPage(locale)
    .then((data) => data.solutions.length > 0)
    .catch(() => false);
  const shouldShowLinkToWebinars = await getVisibleInListWebinars(locale)
    .then((webinars) => webinars.length > 0)
    .catch(() => false);

  // Disabled eslint rules to to follow https://next-intl-docs.vercel.app/docs/getting-started/app-router-client-components guide
  // eslint-disable-next-line functional/no-let
  let messages;
  // eslint-disable-next-line functional/no-try-statements
  try {
    messages = (await import(`../../messages/${locale}.json`)).default;
  } catch {
    notFound();
  }

  return (
    <html lang={locale} className={titilliumWeb.variable}>
      <ThemeRegistry options={{ key: 'mui' }}>
        <NextIntlContext
          locale={locale}
          messages={messages}
          timeZone='Europe/Rome'
        >
          <BodyWrapper>
            <CookieBannerScript
              cookieDomainScript={cookieDomainScript}
              cookieScript={
                useNewCookie
                  ? cookieScriptUrl
                  : 'https://cdn.cookielaw.org/scripttemplates/otSDKStub.js'
              }
            />
            <MixpanelInit
              enableMixpanel={isProduction}
              token={mixpanelToken}
              apiHost={mixpanelApiHost}
            />
            <AuthProvider>
              <UserProvider>
                <ConsentUpdateModal />
                {qualtricsFeatureFlag === 'true' && (
                  <QualtricsIntercept webinars={webinars} />
                )}
                <ChatbotProvider isChatbotVisible={isChatbotActive}>
                  <SiteHeader
                    locale={locale}
                    products={products}
                    shouldShowLinkToSolutions={shouldShowLinkToSolutions}
                    shouldShowLinkToWebinars={shouldShowLinkToWebinars}
                  />
                  <ErrorBoundary errorComponent={Error}>
                    <main>
                      <Box sx={{ marginTop: `${SITE_HEADER_HEIGHT}px` }}>
                        {children}
                      </Box>
                    </main>
                  </ErrorBoundary>
                  <SiteFooter />
                </ChatbotProvider>
              </UserProvider>
            </AuthProvider>
          </BodyWrapper>
        </NextIntlContext>
      </ThemeRegistry>
    </html>
  );
}
