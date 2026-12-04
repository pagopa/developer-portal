import { fireEvent, render, screen } from '@testing-library/react';
import GuideFeedbackLink from '@/components/atoms/GuideFeedbackLink/GuideFeedbackLink';

it('loads the guide survey only while the feedback panel is expanded', () => {
  const label = 'Leave feedback';
  const href = 'https://survey.example.com/?nome_manuale=Product+guide';
  render(<GuideFeedbackLink label={label} href={href} />);

  const button = screen.getByRole('button', { name: label });
  expect(button.getAttribute('aria-expanded')).toBe('false');
  expect(screen.queryByTitle(label)).toBeNull();

  fireEvent.click(button);
  expect(button.getAttribute('aria-expanded')).toBe('true');
  expect(screen.getByTitle(label).getAttribute('src')).toBe(href);

  fireEvent.click(button);
  expect(button.getAttribute('aria-expanded')).toBe('false');
  expect(screen.queryByTitle(label)).toBeNull();
});
