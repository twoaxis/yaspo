import React from 'react';
import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import Button from '../../../../src/ui/common/input/Button.jsx';

describe('Button component', () => {
	it('renders correctly with given children text', () => {
		render(<Button>Click Me</Button>);
		const buttonElement = screen.getByRole('button', { name: /click me/i });

		expect(buttonElement).toBeInTheDocument();
		expect(buttonElement).toHaveTextContent('Click Me');
	});

	it('can be disabled', () => {
		render(<Button disabled>Disabled Button</Button>);
		const buttonElement = screen.getByRole('button', { name: /disabled button/i });

		expect(buttonElement).toBeDisabled();
		// Assert that styled-components rule applied opacity correctly, or at least exists
		// Note: jest-dom is useful here for general states.
	});

	it('calls onClick when clicked', () => {
		// Mock the click function
		let clicked = false;
		const handleClick = () => { clicked = true; };

		render(<Button onClick={handleClick}>Clickable</Button>);

		const buttonElement = screen.getByRole('button', { name: /clickable/i });
		buttonElement.click();

		expect(clicked).toBe(true);
	});
});
