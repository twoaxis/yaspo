import React, { useState, useContext, useEffect, act } from "react";
import styled from "styled-components";
import Button from "../../../../../common/input/Button";
import Modal from "../../../../../common/prompts/Modal";
import StudentContext from "../../../../../../context/StudentContext";
import StudentService from "../../../../../../services/student.service";
import { faUser } from "@fortawesome/free-regular-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";

const Title = styled.p`
	margin-bottom: 15px;
	font-size: 24px;
`;
const SearchInput = styled.input`
	width: 100%;
	padding: 10px;
	border: 1px solid #838383;
	border-radius: 8px;
	outline: none;
`;
const List = styled.ul`
	border: solid 1px black;
	border-radius: 10px;
	list-style: none;
	margin-top: 10px;
	max-height: 300px;
	overflow-y: auto;
`;
const ListItem = styled.li`
	display: flex;
	align-items: center;
	font-size: 14px;
	padding: 10px 15px;
	border-bottom: solid 1px black;
	cursor: pointer;
	text-decoration: none;
	color: black;
	background-color: ${({ active }) =>
		active ? "var(--color-background-secondary)" : "white"};
	&:last-child {
		border-bottom: none;
		border-radius: 0 0 10px 10px;
	}
	&:first-child {
		border-radius: ${({oneselected}) => oneselected? "10px" : "10px 10px 0 0"};

	}
	&:hover {
		background-color: var(--color-background-secondary);
	}
`;
const SmallAvatarContainer = styled.div`
	display: flex;
	align-items: center;
	justify-content: center;
	width: 30px;
	height: 30px;
	background-color: #eaddff;
	border-radius: 50%;
	margin-right: 15px;
	flex-shrink: 0;
	position: relative;
	overflow: hidden;
	svg {
		font-size: 1.2rem;
		color: #4f378a;
		position: absolute;
		top: 6px;
	}
`;
const ButtonContainer = styled(Button)`
	margin-top: 15px;
	width: 100%;
`;

export default function NewRecord({ onDismiss, onContinue }) {
	const studentservice = new StudentService();
	const { students, setStudents } = useContext(StudentContext);
	const [searchTerm, setSearchTerm] = useState("");

	useEffect(() => {
		(async () => {
			try {
				const data = await studentservice.getStudents();
				setStudents(data);
			} catch (err) {
				console.error("Failed to fetch students:", err);
			}
		})();
	}, []);

	const [selectedStudent, setSelectedStudent] = useState("");
	const [selectedname, setSelectedName] = useState("");
	const handleStudentSelect = (student) => {
		setSelectedStudent(student.id);
		setSelectedName(student.name);
	};

	const filterStudents = (term) => {
		const lowerCaseTerm = term.toLowerCase();
		const Filtered = students.filter((student) =>
			student.name.toLowerCase().includes(lowerCaseTerm),
		);
		return Filtered;
	};

	return (
		<>
			<Modal onDismiss={onDismiss}>
				<Title>	Choose Student </Title>
				<SearchInput
					placeholder="Search Students ..."
					onChange={(e) => setSearchTerm(e.target.value)}
				/>
				<List>

					{filterStudents(searchTerm).length === 0 && (
						<p>No students found.</p>
					)}
					{filterStudents(searchTerm).map((student) => (
						<>
							<ListItem
								oneselected={filterStudents(searchTerm).length === 1}
								active={selectedStudent === student.id}
								onClick={() => handleStudentSelect(student)}
								key={student.id}
							>
								<SmallAvatarContainer>
									<FontAwesomeIcon icon={faUser} />
								</SmallAvatarContainer>
								{student.name}
							</ListItem>
						</>
					))}
				</List>
				<ButtonContainer
					disabled={!selectedStudent}
					onClick={() => {
						onContinue(selectedStudent, selectedname);
						onDismiss();
					}}
				>
					Continue
				</ButtonContainer>
			</Modal>
		</>
	);
}
