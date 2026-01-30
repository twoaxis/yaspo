import React, { useState, useEffect, useContext } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faCircleUser,
	faSearch,
	faUserCircle,
	faTrashAlt,
	faSpinner,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import StudentService from "../../../../../services/student.service";
import StudentContext from "../../../../../context/StudentContext";
import StudentModal from "./StudentModal";
import ErrorNotice from "../../../../common/notice/Error";
import Alert from "../../../../common/prompts/Alert";

export default function StudentsPage() {
	const studentservice = new StudentService();
	const { students, setStudents } = useContext(StudentContext);

	const [selectedStudent, setSelectedStudent] = useState(null);
	const [searchTerm, setSearchTerm] = useState("");
	const [showModal, setShowModal] = useState(false);
	const [error, setError] = useState(false);
	const [pending, setPending] = useState(true);
	const [showAlert, setShowAlert] = useState(false);

	useEffect(() => {
		(async () => {
			try {
				const data = await studentservice.getStudents();
				setStudents(data);
			} catch {
				setError(true);
			} finally {
				setPending(false);
			}
		})();
	}, []);

	const handleDeleteStudent = async () => {
		if (!selectedStudent) return;

		try {
			await studentservice.deleteStudent(selectedStudent.id);
			setStudents((prev) =>
				prev.filter((s) => s.id !== selectedStudent.id),
			);
			setSelectedStudent(null);
			setShowAlert(false);
		} catch (err) {
			console.error("Failed to delete student:", err);
			setError(true);
		}
	};

	const filteredStudents = students?.filter((s) =>
		s.name.toLowerCase().includes(searchTerm.toLowerCase()),
	);

	if (pending)
		return (
			<LoadingWrapper>
				<FontAwesomeIcon icon={faSpinner} spin size="2x" />
			</LoadingWrapper>
		);
	if (error) return <ErrorNotice />;

	return (
		<PageContainer>
			<StudentsListSection>
				<Header>
					<TitleContainer>
						<h2>Students ({students?.length || 0})</h2>
						<AddButton onClick={() => setShowModal(true)}>
							<FontAwesomeIcon icon={faAdd} />
						</AddButton>
					</TitleContainer>

					<SearchWrapper>
						<FontAwesomeIcon
							icon={faSearch}
							className="search-icon"
						/>
						<SearchInput
							placeholder="Filter Students"
							value={searchTerm}
							onChange={(e) => setSearchTerm(e.target.value)}
						/>
					</SearchWrapper>
				</Header>

				<ListBody>
					{filteredStudents?.map((student) => (
						<StudentItem
							key={student.id}
							active={selectedStudent?.id === student.id}
							onClick={() => setSelectedStudent(student)}
						>
							<UserIcon icon={faCircleUser} />
							<span>{student.name}</span>
						</StudentItem>
					))}
				</ListBody>
			</StudentsListSection>

			<DetailsSection>
				{!selectedStudent ? (
					<EmptyState>
						<LargeAvatarContainer>
							<FontAwesomeIcon icon={faUserCircle} />
						</LargeAvatarContainer>
						<h3>Select a student</h3>
						<p>
							Select a student to view their information, edit, or
							delete them.
						</p>
					</EmptyState>
				) : (
					<ProfileCard>
						<ProfileHeader>
							<LargeAvatarContainer>
								<FontAwesomeIcon icon={faUserCircle} />
							</LargeAvatarContainer>
							<StudentName>{selectedStudent.name}</StudentName>
							<StudentEmail>{selectedStudent.email}</StudentEmail>
							<AddedDate>
								Added{" "}
								{new Date(
									selectedStudent.created_at,
								).toLocaleDateString("en-GB")}
							</AddedDate>
						</ProfileHeader>

						<ActionButtonsGroup>
							<UpdateBtn>Update Info</UpdateBtn>
							<ResetBtn>Reset Password</ResetBtn>
							<DeleteBtn onClick={() => setShowAlert(true)}>
								<FontAwesomeIcon icon={faTrashAlt} />
							</DeleteBtn>
						</ActionButtonsGroup>
					</ProfileCard>
				)}
			</DetailsSection>

			{showModal && (
				<StudentModal onDismiss={() => setShowModal(false)} />
			)}
			{showAlert && (
				<Alert
					title="Delete student"
					message={`Are you sure you want to delete ${selectedStudent.name}?`}
					status="error"
					button="Delete"
					onClose={() => setShowAlert(false)}
					onContinue={handleDeleteStudent}
				/>
			)}
		</PageContainer>
	);
}

const PageContainer = styled.div`
	display: flex;
	height: 100vh;
	background-color: #fff;
`;

const StudentsListSection = styled.div`
	width: 350px;
	border-right: 1px solid #eee;
	display: flex;
	flex-direction: column;
`;

const Header = styled.div`
	padding: 20px;
	border-bottom: 1px solid #eee;
`;

const TitleContainer = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 15px;
	h2 {
		font-size: 1.5rem;
		font-weight: 600;
		margin: 0;
	}
`;

const AddButton = styled.button`
	background-color: #a31d1d;
	color: white;
	border: none;
	width: 32px;
	height: 32px;
	border-radius: 6px;
	cursor: pointer;
	display: flex;
	align-items: center;
	justify-content: center;
	&:hover {
		background-color: #821616;
	}
`;

const SearchWrapper = styled.div`
	position: relative;
	.search-icon {
		position: absolute;
		left: 10px;
		top: 50%;
		transform: translateY(-50%);
		color: #aaa;
	}
`;

const SearchInput = styled.input`
	width: 100%;
	padding: 10px 10px 10px 35px;
	border: 1px solid #ddd;
	border-radius: 8px;
	outline: none;
`;

const ListBody = styled.div`
	flex: 1;
	overflow-y: auto;
`;

const StudentItem = styled.div`
	display: flex;
	align-items: center;
	padding: 15px 20px;
	border-bottom: 1px solid #f9f9f9;
	cursor: pointer;
	background-color: ${(props) => (props.active ? "#f0f0f0" : "transparent")};
	&:hover {
		background-color: #f5f5f5;
	}
	span {
		font-size: 1rem;
		color: #333;
		font-weight: 500;
	}
`;

const UserIcon = styled(FontAwesomeIcon)`
	color: #9b72cf;
	margin-right: 15px;
	font-size: 1.8rem;
`;

const DetailsSection = styled.div`
	flex: 1;
	display: flex;
	justify-content: center;
	background-color: #fff;
	margin-top: 40px;
	h3 {
		color: black;
		font-size: 1.5rem;
		font-weight: 600;
	}
`;

const ProfileCard = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	width: 100%;
	max-width: 450px;
`;

const ProfileHeader = styled.div`
	text-align: center;
	margin-bottom: 30px;
`;

const LargeAvatarContainer = styled.div`
	font-size: 10rem;
	color: #f2a4a4;
	margin-bottom: 10px;
`;

const StudentName = styled.h2`
	font-size: 26px;
	font-weight: 600;
	margin: 5px 0;
`;

const StudentEmail = styled.p`
	color: #666;
	margin: 0;
`;

const AddedDate = styled.p`
	color: #999;
	font-size: 13px;
	margin-top: 5px;
`;

const ActionButtonsGroup = styled.div`
	display: flex;
	gap: 10px;
	width: 100%;
	justify-content: center;
`;

const UpdateBtn = styled.button`
	background-color: #a31d1d;
	color: white;
	border: none;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
`;

const ResetBtn = styled.button`
	background-color: white;
	border: 1px solid #ccc;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
`;

const DeleteBtn = styled.button`
	background-color: white;
	border: 1px solid #ccc;
	padding: 10px 12px;
	border-radius: 8px;
	cursor: pointer;
	color: #666;
	&:hover {
		color: #a31d1d;
		border-color: #a31d1d;
	}
`;

const EmptyState = styled.div`
	text-align: center;
	color: #777;
`;
const LoadingWrapper = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	height: 100vh;
`;
