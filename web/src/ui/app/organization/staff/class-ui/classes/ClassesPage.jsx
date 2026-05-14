import styled from "styled-components";
import { useContext, useEffect, useState } from "react";
import ClassService from "../../../../../../services/class.service";
import usePermission from "../../../../../../hooks/usePermission";
import UserContext from "../../../../../../context/UserContext";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
	faPlus,
	faTimes,
	faChevronRight,
} from "@fortawesome/free-solid-svg-icons";
import { useNavigate } from "react-router-dom";
import Modal from "../../../../../common/prompts/Modal";
import Button from "../../../../../common/input/Button";
import ErrorNotice from "../../../../../common/notice/Error";
import Alert from "../../../../../common/prompts/Alert";
import {
	SkeletonCard,
	SkeletonClasses,
} from "../../../../../common/skeleton/Skeleton.jsx";

const PageContainer = styled.div`
	padding: 40px;
	height: 100vh;
	display: flex;
	flex-direction: column;
	background-color: #fff;
`;

const Header = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 30px;
`;

const Title = styled.h2`
	font-size: 1.5rem;
	font-weight: 500;
	margin: 0;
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

const ClassesGrid = styled.div`
	display: flex;
	flex-wrap: wrap;
	gap: 15px;
`;

const ClassCard = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	background-color: #f4f4f4;
	padding: 15px 20px;
	border-radius: 8px;
	width: 250px;
	cursor: ${(props) => (props.disabled ? "not-allowed" : "pointer")};
	transition: background-color 0.2s ease;
	opacity: ${(props) => (props.disabled ? 0.7 : 1)};

	&:hover {
		background-color: ${(props) =>
			props.disabled ? "#f4f4f4" : "#e9e9e9"};
	}

	span {
		font-size: 14px;
		font-weight: 500;
	}
`;

const AddClassCard = styled.div`
	display: flex;
	align-items: center;
	justify-content: center;
	border: 1px dashed #ccc;
	padding: 15px 20px;
	border-radius: 8px;
	width: 250px;
	cursor: pointer;
	color: #666;
	gap: 10px;

	&:hover {
		background-color: #f9f9f9;
	}
`;

const DeleteIcon = styled(FontAwesomeIcon)`
	color: #666;
	&:hover {
		color: #a31d1d;
	}
`;

const ArrowIcon = styled(FontAwesomeIcon)`
	color: #666;
`;

const LoadingWrapper = styled.div`
	display: flex;
	justify-content: center;
	align-items: center;
	flex: 1;
	font-size: 40px;
	color: #666;
`;

const ModalTitle = styled.h3`
	font-size: 20px;
	margin-bottom: 20px;
`;

const FormGroup = styled.div`
	margin-bottom: 20px;
`;

const Label = styled.label`
	display: block;
	margin-bottom: 8px;
	font-size: 14px;
	color: #444;
`;

const Input = styled.input`
	width: 100%;
	padding: 10px;
	border: 1px solid #ccc;
	border-radius: 6px;
	font-size: 14px;
`;

const CenteredButton = styled.div`
	display: flex;
	justify-content: center;
`;

export default function ClassesPage() {
	const classService = new ClassService();
	const { user } = useContext(UserContext);
	const { hasPermission } = usePermission();
	const navigate = useNavigate();

	const [classes, setClasses] = useState([]);
	const [myClassIds, setMyClassIds] = useState([]);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState(false);

	const [showAddModal, setShowAddModal] = useState(false);
	const [newClassName, setNewClassName] = useState("");
	const [addError, setAddError] = useState("");
	const [isAdding, setIsAdding] = useState(false);

	const [classToDelete, setClassToDelete] = useState(null);

	const canManageClasses = hasPermission("MANAGE_CLASSES");
	const canSeeAllClasses =
		canManageClasses ||
		hasPermission("MANAGE_STUDENTS") ||
		hasPermission("MANAGE_STAFF");

	const loadClasses = async () => {
		setLoading(true);
		setError(false);
		try {
			let data;
			let myClassesData = await classService.getMyClasses();
			setMyClassIds(myClassesData.map((c) => c.id));

			if (canSeeAllClasses) {
				data = await classService.getClasses();
			} else {
				data = myClassesData;
			}
			setClasses(data);
		} catch (err) {
			console.error(err);
			setError(true);
		} finally {
			setLoading(false);
		}
	};

	useEffect(() => {
		loadClasses();
	}, [canSeeAllClasses]);

	const handleAddClass = async () => {
		setAddError("");
		if (!newClassName.trim()) {
			setAddError("Class name is required.");
			return;
		}

		setIsAdding(true);
		try {
			await classService.createClass(newClassName);
			setShowAddModal(false);
			setNewClassName("");
			loadClasses();
		} catch (err) {
			setAddError("Failed to create class.");
		} finally {
			setIsAdding(false);
		}
	};

	const handleDeleteClass = async () => {
		if (!classToDelete) return;
		try {
			await classService.deleteClass(classToDelete.id);
			setClassToDelete(null);
			loadClasses();
		} catch (err) {
			console.error("Failed to delete class.");
		}
	};

	const openClass = (id) => {
		if (!myClassIds.includes(id)) return;
		navigate(`/staff/classes/${id}/announcements`);
	};

	if (loading) {
		return (
			<PageContainer>
				<Header>
					<Title>Classes</Title>
				</Header>
				<SkeletonClasses />
			</PageContainer>
		);
	}

	if (error) {
		return (
			<PageContainer>
				<ErrorNotice>Failed to load classes.</ErrorNotice>
			</PageContainer>
		);
	}

	return (
		<PageContainer>
			<Header>
				<Title>Classes</Title>
				{canManageClasses && (
					<AddButton onClick={() => setShowAddModal(true)} aria-label="Add a new class">
						<FontAwesomeIcon icon={faPlus} />
					</AddButton>
				)}
			</Header>

			<ClassesGrid>
				{classes.map((c) => (
					<ClassCard
						key={c.id}
						disabled={!myClassIds.includes(c.id)}
						onClick={() => openClass(c.id)}
					>
						<span>{c.name}</span>
						<div
							style={{
								display: "flex",
								alignItems: "center",
								gap: "15px",
							}}
						>
							{myClassIds.includes(c.id) && (
								<ArrowIcon icon={faChevronRight} />
							)}
							{canManageClasses && (
								<DeleteIcon
									icon={faTimes}
									onClick={(e) => {
										e.stopPropagation();
										setClassToDelete(c);
									}}
									aria-label={`Delete class ${c.name}`}
									role="button"
								/>
							)}
						</div>
					</ClassCard>
				))}
				{canManageClasses && (
					<AddClassCard onClick={() => setShowAddModal(true)}>
						<FontAwesomeIcon icon={faPlus} />
						<span>Add a New Class</span>
					</AddClassCard>
				)}
			</ClassesGrid>

			{showAddModal && (
				<Modal onDismiss={() => setShowAddModal(false)} width={400}>
					<ModalTitle>Add a New Class</ModalTitle>
					<FormGroup>
						<Label>Class Name</Label>
						<Input
							type="text"
							placeholder="e.g. Math 2025"
							value={newClassName}
							onChange={(e) => setNewClassName(e.target.value)}
						/>
					</FormGroup>
					{addError && (
						<ErrorNotice style={{ marginBottom: "15px" }}>
							{addError}
						</ErrorNotice>
					)}
					<CenteredButton>
						<Button
							onClick={handleAddClass}
							disabled={isAdding}
							style={{ width: "100%" }}
						>
							Create Class
						</Button>
					</CenteredButton>
				</Modal>
			)}

			{classToDelete && (
				<Alert
					title="Delete class"
					message={`Are you sure you want to delete ${classToDelete.name}? This action cannot be undone.`}
					status="error"
					button="Delete"
					onClose={() => setClassToDelete(null)}
					onContinue={handleDeleteClass}
				/>
			)}
		</PageContainer>
	);
}
