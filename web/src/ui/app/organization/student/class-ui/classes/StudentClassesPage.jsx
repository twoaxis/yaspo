import styled from "styled-components";
import { useEffect, useState } from "react";
import ClassService from "../../../../../../services/class.service";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faChevronRight } from "@fortawesome/free-solid-svg-icons";
import { useNavigate } from "react-router-dom";
import ErrorNotice from "../../../../../common/notice/Error";
import { SkeletonCard } from "../../../../../common/skeleton/Skeleton";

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
	cursor: pointer;
	transition: background-color 0.2s ease;

	&:hover {
		background-color: #e9e9e9;
	}

	span {
		font-size: 14px;
		font-weight: 500;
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

export default function StudentClassesPage() {
	const classService = new ClassService();
	const navigate = useNavigate();

	const [classes, setClasses] = useState([]);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState(false);

	const loadClasses = async () => {
		setLoading(true);
		setError(false);
		try {
			const data = await classService.getMyClasses();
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
	}, []);

	const openClass = (id) => {
		navigate(`/student/classes/${id}/announcements`);
	};

	if (loading) {
		return (
			<PageContainer>
				<Header>
					<Title>Classes</Title>
				</Header>
				<ClassesGrid>
					{Array.from({ length: 4 }).map((_, idx) => (
						<SkeletonCard key={idx} width="250px" height="50px" />
					))}
				</ClassesGrid>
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
			</Header>

			<ClassesGrid>
				{classes.map((c) => (
					<ClassCard key={c.id} onClick={() => openClass(c.id)}>
						<span>{c.name}</span>
						<ArrowIcon icon={faChevronRight} />
					</ClassCard>
				))}
				{classes.length === 0 && (
					<p style={{ color: "#666" }}>You are not enrolled in any classes.</p>
				)}
			</ClassesGrid>
		</PageContainer>
	);
}
