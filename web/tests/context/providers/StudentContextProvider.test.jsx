import React, { useContext } from 'react';
import { render, screen, waitFor, act } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import StudentContextProvider from '../../../src/context/providers/StudentContextProvider.jsx';
import StudentContext from '../../../src/context/StudentContext.js';

// Mock the StudentService
vi.mock('../../../src/services/student.service.js', () => {
	return {
		default: class MockStudentService {
			getStudents = vi.fn().mockResolvedValue([{ id: 1, name: 'Alice' }, { id: 2, name: 'Bob' }]);
		}
	};
});

// A dummy component to consume the context
const DummyConsumer = () => {
	const { students, fetchStudents } = useContext(StudentContext);

	return (
		<div>
			<div data-testid="student-count">{students.length}</div>
			<ul data-testid="student-list">
				{students.map(s => <li key={s.id}>{s.name}</li>)}
			</ul>
			<button onClick={() => fetchStudents()}>Refetch</button>
		</div>
	);
};

describe('StudentContextProvider', () => {

	it('initially has empty students, then fetches and populates students', async () => {
		render(
			<StudentContextProvider>
				<DummyConsumer />
			</StudentContextProvider>
		);

		// At first render before useEffect resolves, count should be 0
		expect(screen.getByTestId('student-count')).toHaveTextContent('0');

		// Wait for the mock fetch to resolve and state to update
		await waitFor(() => {
			expect(screen.getByTestId('student-count')).toHaveTextContent('2');
		});

		// Check if list renders
		expect(screen.getByText('Alice')).toBeInTheDocument();
		expect(screen.getByText('Bob')).toBeInTheDocument();
	});

	it('can manually refetch students', async () => {
		render(
			<StudentContextProvider>
				<DummyConsumer />
			</StudentContextProvider>
		);

		await waitFor(() => {
			expect(screen.getByTestId('student-count')).toHaveTextContent('2');
		});

		// Trigger fetch again via dummy component
		const button = screen.getByRole('button', { name: /refetch/i });

		await act(async () => {
			button.click();
		});

		// Result shouldn't change functionally but it verifies the function does not throw
		expect(screen.getByTestId('student-count')).toHaveTextContent('2');
	});
});
