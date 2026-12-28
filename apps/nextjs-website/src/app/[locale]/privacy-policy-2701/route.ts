import privacyPolicyHtml from './informativa_privacy_pagopa_developer_portal.html';

const ALLOWED_LOCALE = 'it';

type RouteParams = {
  readonly params: Promise<{ readonly locale: string }>;
};

export async function GET(_request: Request, { params }: RouteParams) {
  const { locale } = await params;

  if (locale !== ALLOWED_LOCALE) {
    return new Response(null, { status: 404 });
  }

  return new Response(privacyPolicyHtml, {
    headers: {
      'Content-Type': 'text/html; charset=utf-8',
      'X-Robots-Tag': 'noindex, nofollow',
    },
  });
}
