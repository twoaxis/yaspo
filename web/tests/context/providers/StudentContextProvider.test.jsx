import React, { useContext } from 'react';
import { render, screen, waitFor, act } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import StudentContextProvider from '../../../src/context/providers/StudentContextProvider.jsx';
import StudentContext from '../../../src/context/StudentContext.js';

vi.mock('../../../src/services/student.service.js', () => {
	return {
		default: class MockStudentService {
			getStudents = vi.fn().mockResolvedValue([{ id: 1, name: 'Alice' }, { id: 2, name: 'Bob' }]);
		}
	};
});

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

		expect(screen.getByTestId('student-count')).toHaveTextContent('0');

		await waitFor(() => {
			expect(screen.getByTestId('student-count')).toHaveTextContent('2');
		});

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

		const button = screen.getByRole('button', { name: /refetch/i });

		await act(async () => {
			button.click();
		});

		expect(screen.getByTestId('student-count')).toHaveTextContent('2');
	});
});
