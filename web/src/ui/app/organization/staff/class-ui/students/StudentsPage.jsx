import React, { useState, useEffect, useContext, useMemo } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faAdd,
	faSearch,
	faTrashAlt,
	faFileImport,
} from "@fortawesome/free-solid-svg-icons";
import styled from "styled-components";
import StudentService from "../../../../../../services/student.service";
import { trackEvent } from "../../../../../../lib/analytics";
import StudentContext from "../../../../../../context/StudentContext";
import StudentModal from "./StudentModal";
import UpdateStudentModal from "./UpdateStudentModal";
import ResetPasswordStudentModal from "./ResetPasswordStudentModal";
import BulkImportStudentsModal from "../../../../common/bulk-import/BulkImportStudentsModal";
import ErrorNotice from "../../../../../common/notice/Error";
import Alert from "../../../../../common/prompts/Alert";
import AssignClassesModal from "../../common/AssignClassesModal";
import { faUser } from "@fortawesome/free-regular-svg-icons";
import usePermission from "../../../../../../hooks/usePermission";
import UserContext from "../../../../../../context/UserContext";
import { Navigate } from "react-router-dom";
import { hasReachedStudentLimit } from "../../../../../../util/plan.util";
import {
	SkeletonCard,
	SkeletonTable,
	SkeletonPage,
	SkeletonOverlay,
	SkeletonStudents,
} from "../../../../../common/skeleton/Skeleton.jsx";

export default function StudentsPage() {
	const { user } = useContext(UserContext);
	const { hasPermission } = usePermission();
	const studentservice = new StudentService();
	const { students, setStudents } = useContext(StudentContext);

	if (user && user.type !== "STAFF") {
		return <Navigate to="/student" replace />;
	}

	const [selectedStudent, setSelectedStudent] = useState(null);
	const [searchTerm, setSearchTerm] = useState("");
	const [showAssignModal, setShowAssignModal] = useState(false);
	const [showModal, setShowModal] = useState(false);
	const [showBulkModal, setShowBulkModal] = useState(false);
	const [showUpdateModal, setShowUpdateModal] = useState(false);
	const [showResetPasswordModal, setShowResetPasswordModal] = useState(false);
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
			trackEvent("delete_student", { student_id: selectedStudent.id });
			setSelectedStudent(null);
			setShowAlert(false);
		} catch (err) {
			console.error("Failed to delete student:", err);
			setError(true);
		}
	};

	const filteredStudents = useMemo(() => {
		if (!students) return undefined;
		const lowercasedTerm = searchTerm.toLowerCase();
		return students.filter((s) =>
			s.name.toLowerCase().includes(lowercasedTerm),
		);
	}, [students, searchTerm]);

	const isLimitReached = hasReachedStudentLimit(user?.tenant?.plan, students?.length || 0);

	if (pending) return <SkeletonStudents count={4} />;
	if (error) return <ErrorNotice />;

	return (
		<PageContainer>
			<StudentsListSection>
				<Header>
					<TitleContainer>
						<h2>Students ({students?.length || 0})</h2>
						{hasPermission("MANAGE_STUDENTS") && (
							<ButtonsContainer>
								<AddButton
									onClick={() => setShowBulkModal(true)}
									title="Import CSV/Excel"
									aria-label="Import CSV or Excel file"
									disabled={isLimitReached}
									style={{ opacity: isLimitReached ? 0.5 : 1, cursor: isLimitReached ? 'not-allowed' : 'pointer' }}
								>
									<FontAwesomeIcon icon={faFileImport} />
								</AddButton>
								<AddButton
									onClick={() => setShowModal(true)}
									title="Add Student"
									aria-label="Add a new student"
									disabled={isLimitReached}
									style={{ opacity: isLimitReached ? 0.5 : 1, cursor: isLimitReached ? 'not-allowed' : 'pointer' }}
								>
									<FontAwesomeIcon icon={faAdd} />
								</AddButton>
							</ButtonsContainer>
						)}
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
							<SmallAvatarContainer>
								<FontAwesomeIcon icon={faUser} />
							</SmallAvatarContainer>

							<span>{student.name}</span>
						</StudentItem>
					))}
				</ListBody>
			</StudentsListSection>
			<DetailsSection>
				{!selectedStudent ? (
					<EmptyState>
						<LargeAvatarContainer>
							<FontAwesomeIcon icon={faUser} />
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
								<FontAwesomeIcon icon={faUser} />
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

						{hasPermission("MANAGE_STUDENTS") && (
							<ActionButtonsGroup>
								{user?.tenant?.type === "ORGANIZATION" && (
									<AssignBtn
										onClick={() => setShowAssignModal(true)}
										disabled={
											!hasPermission("MANAGE_STUDENTS")
										}
									>
										Assign Classes
									</AssignBtn>
								)}
								<UpdateBtn
									onClick={() => setShowUpdateModal(true)}
								>
									Update Info
								</UpdateBtn>
								<ResetBtn
									onClick={() =>
										setShowResetPasswordModal(true)
									}
								>
									Reset Password
								</ResetBtn>
								<DeleteBtn onClick={() => setShowAlert(true)} aria-label="Delete student">
									<FontAwesomeIcon icon={faTrashAlt} />
								</DeleteBtn>
							</ActionButtonsGroup>
						)}
					</ProfileCard>
				)}
			</DetailsSection>
			{showModal && (
				<StudentModal onDismiss={() => setShowModal(false)} />
			)}
			{showBulkModal && (
				<BulkImportStudentsModal
					onDismiss={() => setShowBulkModal(false)}
				/>
			)}
			{showUpdateModal && (
				<UpdateStudentModal
					onDismiss={() => setShowUpdateModal(false)}
					studentData={selectedStudent}
					setSelectedStudent={setSelectedStudent}
				/>
			)}
			{showResetPasswordModal && (
				<ResetPasswordStudentModal
					onDismiss={() => setShowResetPasswordModal(false)}
					studentData={selectedStudent}
					setSelectedStudent={setSelectedStudent}
				/>
			)}{" "}
			{showAssignModal && (
				<AssignClassesModal
					onDismiss={() => setShowAssignModal(false)}
					userTarget={selectedStudent}
					userType="STUDENT"
				/>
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
	flex: 1;
	border-right: 1px solid #d3d3d3;
	display: flex;
	flex-direction: column;
`;

const Header = styled.div`
	padding: 20px;
	border-bottom: 1px solid #d3d3d3;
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

const ButtonsContainer = styled.div`
	display: flex;
	gap: 10px;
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
	&:hover:not(:disabled) {
		background-color: #821616;
	}
	&:disabled {
		background-color: #a31d1d;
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
	border: 1px solid #838383;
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
	border-bottom: 1px solid #d3d3d3;
	cursor: pointer;

	background-color: ${({ active }) =>
		active ? "var(--color-primary)" : "#fff"};

	color: ${({ active }) => (active ? "var(--color-background)" : "#222")};

	transition: all 0.2s ease;

	&:hover {
		background-color: ${({ active }) =>
			active ? "var(--color-primary)" : "#f5f5f5"};
		color: ${({ active }) => (active ? "var(--color-background)" : "#222")};
	}
	span {
		font-size: 1rem;
		font-weight: 500;
		color: inherit;
	}
`;

const SmallAvatarContainer = styled.div`
	display: flex;
	align-items: center;
	justify-content: center;
	width: 40px;
	height: 40px;
	background-color: #eaddff;
	border-radius: 50%;
	margin-right: 15px;
	flex-shrink: 0;
	position: relative;
	overflow: hidden;
	svg {
		font-size: 1.7rem;
		color: #4f378a;
		position: absolute;
		top: 10px;
	}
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
	display: flex;
	align-items: center;
	justify-content: center;
	width: 150px;
	height: 150px;
	background-color: #f49a9a;
	border-radius: 50%;
	margin: 0 auto 20px auto;
	overflow: hidden;
	position: relative;
	svg {
		font-size: 7rem;
		color: #a72222;
		position: absolute;
		top: 37px;
	}
`;

const StudentName = styled.h2`
	font-size: 26px;
	font-weight: 600;
	margin: 5px 0;
`;

const StudentEmail = styled.p`
	color: #838383;
	margin: 0;
`;

const AddedDate = styled.p`
	color: #838383;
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
	border: 1px solid #838383;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
`;

const AssignBtn = styled.button`
	background-color: white;
	border: 1px solid #838383;
	padding: 10px 20px;
	border-radius: 8px;
	flex: 2;
	cursor: pointer;
	&:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
	&:hover:not(:disabled) {
		background-color: #f5f5f5;
	}
`;

const DeleteBtn = styled.button`
	background-color: white;
	border: 1px solid #838383;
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
	p {
		padding-left: 20px;
		width: 70%;
		margin: 0 auto;
	}
`;
const LoadingWrapper = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	height: 100vh;
	font-size: 60px;
`;
