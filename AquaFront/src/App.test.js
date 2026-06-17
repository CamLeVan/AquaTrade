import { render, screen } from '@testing-library/react';

test('test environment renders React content', () => {
  render(<div>AquaTrade test ready</div>);
  expect(screen.getByText(/AquaTrade test ready/i)).toBeInTheDocument();
});
