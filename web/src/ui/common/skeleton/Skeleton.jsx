import React from "react";
import styled, { keyframes } from "styled-components";

const shimmer = keyframes`
    100% {
        transform: translateX(100%);
    }
`;

export const BaseSkeleton = styled.div`
	position: relative;
	overflow: hidden;
	background-color: #e3e3e3;
	border-radius: ${({ rounded }) => (rounded ? "999px" : "8px")};
	width: ${({ width }) => width || "100%"};
	height: ${({ height }) => height || "16px"};
	margin: ${({ m }) => m || "0"};
	margin-bottom: ${({ mb }) => (mb !== undefined ? mb : "12px")};
	max-width: ${({ maxWidth }) => maxWidth || "100%"};

	&::after {
		content: "";
		position: absolute;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		transform: translateX(-100%);
		background: linear-gradient(
			90deg,
			rgba(255, 255, 255, 0) 0%,
			rgba(255, 255, 255, 0.5) 50%,
			rgba(255, 255, 255, 0) 100%
		);
		animation: ${shimmer} 0.2s infinite ease-in-out;
	}
`;

export const SkeletonLine = styled(BaseSkeleton)`
	min-height: 14px;
`;

export const SkeletonBlock = styled(BaseSkeleton)`
	min-height: ${({ height }) => height || "120px"};
`;

export const SkeletonCard = styled(BaseSkeleton)`
	width: ${({ width }) => width || "100%"};
	height: ${({ height }) => height || "120px"};
	border-radius: 16px;
`;

export const SkeletonRow = styled(BaseSkeleton)`
	display: block;
	width: ${({ width }) => width || "100%"};
	height: ${({ height }) => height || "48px"};
	border-radius: 12px;
	margin: 0;
`;

export const SkeletonOverlay = styled.div`
	position: fixed;
	inset: 0;
	display: flex;
	align-items: center;
	justify-content: center;
	padding: 20px;
	background: rgba(255, 255, 255, 0.95);
	z-index: 1000;
`;

export const SkeletonAvatar = styled(BaseSkeleton)`
	flex-shrink: 0;
	margin-right: ${({ mr }) => mr || "0"};
`;

export const SkeletonPageWrapper = styled.div`
	width: 100%;
`;

export const SkeletonPageItem = styled.div`
	display: flex;
	align-items: flex-start;
	margin-bottom: 28px;
	gap: 16px;
`;

export const SkeletonPageColumn = styled.div`
	flex: 1;
	display: flex;
	flex-direction: column;
	gap: 10px;
	margin-top: 4px;
`;

export function SkeletonPage({ headerWidth = "25%", lines = 5 }) {
	return (
		<SkeletonPageWrapper>
			<SkeletonLine width={headerWidth} height="28px" mb="36px" rounded />
			{Array.from({ length: lines }).map((_, index) => (
				<SkeletonPageItem key={index}>
					<SkeletonAvatar width="50px" height="50px" rounded mb="0" />
					<SkeletonPageColumn>
						<SkeletonLine
							width="25%"
							height="12px"
							rounded
							mb="0"
						/>
						<SkeletonLine
							width="85%"
							height="12px"
							rounded
							mb="0"
						/>
						<SkeletonLine
							width="40%"
							height="12px"
							rounded
							mb="0"
						/>
					</SkeletonPageColumn>
				</SkeletonPageItem>
			))}
		</SkeletonPageWrapper>
	);
}

export const SkeletonTableWrapper = styled.div`
	width: 100%;
	display: grid;
	gap: 12px;
`;

export function SkeletonTable({ rows = 4, rowHeight = "40px" }) {
	return (
		<SkeletonTableWrapper>
			{Array.from({ length: rows }).map((_, index) => (
				<SkeletonRow key={index} height={rowHeight} />
			))}
		</SkeletonTableWrapper>
	);
}

export const ProfileLayoutWrapper = styled.div`
	display: flex;
	height: 100vh;
	background-color: #fff;
	width: 100%;
`;

export const ProfileListSection = styled.div`
	flex: 1;
	border-right: 1px solid #d3d3d3;
	display: flex;
	flex-direction: column;
`;

export const ProfileListHeader = styled.div`
	padding: ${({ padding }) => padding || "20px "};
	border-bottom: 1px solid #d3d3d3;
`;

export const ProfileListHeaderTop = styled.div`
	display: flex;
	justify-content: space-between;
	margin-bottom: 15px;
`;

export const ProfileListBody = styled.div`
	flex: 1;
	padding: ${({ padding }) => padding || "20px"};
`;

export const ProfileListItem = styled.div`
	display: flex;
	align-items: center;
	margin-bottom: ${({ mb }) => mb || "30px"};
`;
export const ProfileListItemContent = styled.div`
	width: ${({ width }) => width || "100%"};
	display: flex;
	flex-flow: row nowrap;
	align-items: center;
	margin-bottom: 5px;
`;
export const ProfileDetailsSection = styled.div`
	flex: 1;
	display: flex;
	justify-content: center;
	margin-top: 40px;
`;

export const ProfileCardLayout = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	width: 100%;
	max-width: 450px;
`;
export function SkeletonProfileLayout() {
	return (
		<ProfileLayoutWrapper>
			<ProfileListSection>
				<ProfileListHeader>
					<ProfileListHeaderTop>
						<SkeletonLine
							width="150px"
							height="28px"
							rounded
							mb="0"
						/>
						<BaseSkeleton
							width="32px"
							height="32px"
							rounded
							mb="0"
						/>
					</ProfileListHeaderTop>
					<SkeletonLine width="100%" height="40px" rounded mb="0" />
				</ProfileListHeader>
				<ProfileListBody>
					{Array.from({ length: 6 }).map((_, i) => (
						<ProfileListItem key={i}>
							<SkeletonAvatar
								width="40px"
								height="40px"
								rounded
								mb="0"
								mr="15px"
							/>
							<SkeletonLine
								width="60%"
								height="16px"
								rounded
								mb="0"
							/>
						</ProfileListItem>
					))}
				</ProfileListBody>
			</ProfileListSection>
			<ProfileDetailsSection>
				<ProfileCardLayout>
					<BaseSkeleton
						width="150px"
						height="150px"
						rounded
						mb="20px"
					/>
					<SkeletonLine
						width="200px"
						height="28px"
						rounded
						mb="10px"
					/>
					<SkeletonLine
						width="150px"
						height="16px"
						rounded
						mb="10px"
					/>
					<SkeletonLine
						width="100px"
						height="14px"
						rounded
						mb="30px"
					/>
				</ProfileCardLayout>
			</ProfileDetailsSection>
		</ProfileLayoutWrapper>
	);
}

export const GridWrapper = styled.div`
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
	gap: 20px;
	width: 100%;
`;

export const GridCard = styled.div`
	background: white;
	border: 1px solid #e0e0e0;
	border-radius: 8px;
	padding: 20px;
	display: flex;
	flex-direction: column;
	gap: 15px;
`;

export const GridCardHeader = styled.div``;

export function SkeletonGrid({ count = 6 }) {
	return (
		<GridWrapper>
			{Array.from({ length: count }).map((_, i) => (
				<GridCard key={i}>
					<GridCardHeader>
						<SkeletonLine
							width="70%"
							height="20px"
							rounded
							mb="10px"
						/>
						<SkeletonLine
							width="40%"
							height="14px"
							rounded
							mb="0"
						/>
					</GridCardHeader>
					<SkeletonLine width="100%" height="40px" rounded mb="0" />
				</GridCard>
			))}
		</GridWrapper>
	);
}

export const QuizSessionWrapper = styled.div`
	width: 100vw;
	height: 100vh;
	background: #f5f5f5;
	display: flex;
	flex-direction: column;
`;

export const QuizSessionHeader = styled.div`
	height: 60px;
	background: white;
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 0 40px;
	box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
`;

export const QuizSessionBody = styled.div`
	flex: 1;
	display: flex;
	padding: 20px;
	gap: 20px;
`;

export const QuizSessionMain = styled.div`
	flex: 1;
	background: white;
	border-radius: 8px;
	padding: 40px;
	display: flex;
	flex-direction: column;
`;

export const QuizSessionOptions = styled.div`
	display: flex;
	flex-direction: column;
	gap: 15px;
	margin-bottom: 40px;
`;

export const QuizSessionNavigation = styled.div`
	display: flex;
	justify-content: space-between;
	margin-top: auto;
`;

export const QuizSessionSidebar = styled.div`
	width: 300px;
	background: white;
	border-radius: 8px;
	padding: 20px;
`;

export const QuizSessionGrid = styled.div`
	display: grid;
	grid-template-columns: repeat(4, 1fr);
	gap: 10px;
`;

export function SkeletonQuizSession() {
	return (
		<QuizSessionWrapper>
			<QuizSessionHeader>
				<SkeletonLine width="200px" height="24px" rounded mb="0" />
				<SkeletonLine width="100px" height="30px" rounded mb="0" />
			</QuizSessionHeader>
			<QuizSessionBody>
				<QuizSessionMain>
					<SkeletonLine
						width="150px"
						height="28px"
						rounded
						mb="30px"
					/>
					<SkeletonLine width="80%" height="32px" rounded mb="15px" />
					<SkeletonLine width="60%" height="32px" rounded mb="40px" />
					<QuizSessionOptions>
						{Array.from({ length: 4 }).map((_, i) => (
							<SkeletonLine
								key={i}
								width="100%"
								height="56px"
								rounded
								mb="0"
							/>
						))}
					</QuizSessionOptions>
					<QuizSessionNavigation>
						<SkeletonLine
							width="120px"
							height="40px"
							rounded
							mb="0"
						/>
						<SkeletonLine
							width="120px"
							height="40px"
							rounded
							mb="0"
						/>
					</QuizSessionNavigation>
				</QuizSessionMain>
				<QuizSessionSidebar>
					<SkeletonLine
						width="120px"
						height="24px"
						rounded
						mb="20px"
					/>
					<QuizSessionGrid>
						{Array.from({ length: 12 }).map((_, i) => (
							<BaseSkeleton
								key={i}
								width="100%"
								height="50px"
								rounded
								mb="0"
							/>
						))}
					</QuizSessionGrid>
				</QuizSessionSidebar>
			</QuizSessionBody>
		</QuizSessionWrapper>
	);
}

export const QuizResultWrapper = styled.div`
	width: 100%;
	max-width: 800px;
	padding: 40px;
`;

export const QuizResultCard = styled.div`
	background: #f5f5f5;
	border-radius: 12px;
	padding: 30px;
	display: flex;
	align-items: center;
	gap: 40px;
	margin-bottom: 30px;
`;

export const QuizResultDetails = styled.div`
	flex: 1;
`;

export function SkeletonQuizResult() {
	return (
		<QuizResultWrapper>
			<SkeletonLine width="200px" height="36px" rounded mb="10px" />
			<SkeletonLine width="300px" height="20px" rounded mb="30px" />
			<QuizResultCard>
				<SkeletonAvatar width="150px" height="150px" rounded mb="0" />
				<QuizResultDetails>
					<SkeletonLine
						width="250px"
						height="28px"
						rounded
						mb="15px"
					/>
					<SkeletonLine
						width="100%"
						height="16px"
						rounded
						mb="10px"
					/>
					<SkeletonLine width="80%" height="16px" rounded mb="0" />
				</QuizResultDetails>
			</QuizResultCard>
			<SkeletonLine width="180px" height="40px" rounded mb="0" />
		</QuizResultWrapper>
	);
}

export const AnnouncementsWrapper = styled.div`
	display: flex;
	flex-direction: column;
	gap: 14px;
	width: 100%;
`;

export const AnnouncementCardItem = styled.div`
	background: white;
	border: 1px solid #e0e0e0;
	border-radius: 8px;
	padding: 20px;
`;

export const AnnouncementHeader = styled.div`
	display: flex;
	align-items: center;
	gap: 15px;
	margin-bottom: 20px;
`;

export const AnnouncementHeaderText = styled.div``;

export function SkeletonAnnouncements({ count = 3 }) {
	return (
		<AnnouncementsWrapper>
			{Array.from({ length: count }).map((_, i) => (
				<AnnouncementCardItem key={i}>
					<AnnouncementHeader>
						<SkeletonAvatar
							width="48px"
							height="48px"
							rounded
							mb="0"
						/>
						<AnnouncementHeaderText>
							<SkeletonLine
								width="150px"
								height="18px"
								rounded
								mb="8px"
							/>
							<SkeletonLine
								width="90px"
								height="14px"
								rounded
								mb="0"
							/>
						</AnnouncementHeaderText>
					</AnnouncementHeader>
					<SkeletonLine
						width="100%"
						height="14px"
						rounded
						mb="10px"
					/>
					<SkeletonLine width="92%" height="14px" rounded mb="10px" />
					<SkeletonLine width="80%" height="14px" rounded mb="16px" />
					<AnnouncementHeader>
						<SkeletonLine
							width="18%"
							height="12px"
							rounded
							mb="0"
						/>
						<SkeletonLine
							width="24%"
							height="12px"
							rounded
							mb="0"
						/>
					</AnnouncementHeader>
				</AnnouncementCardItem>
			))}
		</AnnouncementsWrapper>
	);
}

export const StudentsListWrapper = styled.div`
	display: flex;
	flex-direction: column;
	gap: 12px;
	width: 100%;
`;

export const StudentListItem = styled.div`
	display: flex;
	align-items: center;
	gap: 14px;
	padding: 16px;
	border-radius: 12px;
	background: white;
	border: 1px solid #e0e0e0;
`;

export function SkeletonStudents({ count = 6 }) {
	return (
		<StudentsListWrapper>
			{Array.from({ length: count }).map((_, i) => (
				<StudentListItem key={i}>
					<SkeletonAvatar width="42px" height="42px" rounded mb="0" />
					<div style={{ flex: 1 }}>
						<SkeletonLine
							width="40%"
							height="16px"
							rounded
							mb="8px"
						/>
						<SkeletonLine
							width="25%"
							height="14px"
							rounded
							mb="0"
						/>
					</div>
				</StudentListItem>
			))}
		</StudentsListWrapper>
	);
}

export const ClassesGridWrapper = styled.div`
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
	gap: 15px;
	width: 100%;
`;

export const ClassCardItem = styled(BaseSkeleton)`
	background: #f4f4f4;
	border-radius: 12px;
	padding: 20px;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	height: 55px;
`;

export function SkeletonClasses({ count = 5 }) {
	return (
		<ClassesGridWrapper>
			{Array.from({ length: count }).map((_, i) => (
				<ClassCardItem key={i}>
					<SkeletonLine width="70%" height="20px" rounded />
				</ClassCardItem>
			))}
		</ClassesGridWrapper>
	);
}

export const SkeletonListWrapper = styled.div`
	display: flex;
	flex-direction: column;
	gap: 16px;
	width: 100%;
`;

export const SkeletonListItem = styled.div`
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 20px 24px;
	background: rgba(255, 255, 255, 0.95);
	border: 1px solid rgba(15, 23, 42, 0.08);
	border-radius: 18px;
	box-shadow: 0 14px 40px rgba(15, 23, 42, 0.06);
	gap: 20px;
`;

export const SkeletonListItemContent = styled.div`
	flex: 1;
	display: flex;
	flex-direction: column;
	gap: 12px;
`;

export const SkeletonListItemMeta = styled.div`
	display: flex;
	gap: 14px;
	align-items: center;
`;

export const SkeletonListItemExtras = styled.div`
	display: flex;
	gap: 12px;
	align-items: center;
`;

export function SkeletonList({ rows = 5 }) {
	const titleWidths = ["70%", "62%", "75%", "68%", "72%"];
	const metaWidths = ["48%", "36%", "45%", "42%", "38%"];

	return (
		<SkeletonListWrapper>
			{Array.from({ length: rows }).map((_, index) => (
				<SkeletonListItem key={index}>
					<SkeletonAvatar width="44px" height="44px" rounded mb="0" />
					<SkeletonListItemContent>
						<SkeletonLine
							width={titleWidths[index % titleWidths.length]}
							height="18px"
							rounded
							mb="0"
						/>
						<SkeletonListItemMeta>
							<SkeletonLine
								width={metaWidths[index % metaWidths.length]}
								height="12px"
								rounded
								mb="0"
							/>
							<SkeletonLine
								width="24%"
								height="12px"
								rounded
								mb="0"
							/>
						</SkeletonListItemMeta>
					</SkeletonListItemContent>
					<SkeletonListItemExtras>
						<SkeletonLine
							width="18%"
							height="12px"
							rounded
							mb="0"
						/>
						<SkeletonLine
							width="14%"
							height="12px"
							rounded
							mb="0"
						/>
					</SkeletonListItemExtras>
				</SkeletonListItem>
			))}
		</SkeletonListWrapper>
	);
}

export const QuizSubmissionsContainer = styled.div`
	display: flex;
	width: 100%;
	min-height: 100%;
`;

export const QuizSubmissionsSidebar = styled.div`
	width: 350px;
	border-right: 1px solid #eee;
	padding: 30px;
	background-color: #fafafa;
	position: sticky;
	top: 0;
	height: 100vh;
	overflow-y: auto;
`;

export const QuizSubmissionsContent = styled.div`
	flex: 1;
	padding: 40px;
`;

export const SubmissionItemSkeleton = styled.div`
	padding: 15px;
	margin-bottom: 10px;
	border-radius: 8px;
	background-color: white;
	border: 1px solid #eee;
`;

export const QuestionCardSkeleton = styled.div`
	background-color: white;
	padding: 20px;
	border-radius: 12px;
	margin-bottom: 20px;
	border: 1px solid #eee;
`;

export function SkeletonQuizSubmissions() {
	return (
		<QuizSubmissionsContainer>
			<QuizSubmissionsSidebar>
				<SkeletonLine width="60%" height="28px" rounded mb="20px" />
				{Array.from({ length: 5 }).map((_, i) => (
					<SubmissionItemSkeleton key={i}>
						<SkeletonLine
							width="70%"
							height="18px"
							rounded
							mb="5px"
						/>
						<SkeletonLine
							width="40%"
							height="14px"
							rounded
							mb="5px"
						/>
						<SkeletonLine
							width="50%"
							height="14px"
							rounded
							mb="0"
						/>
					</SubmissionItemSkeleton>
				))}
			</QuizSubmissionsSidebar>
			<QuizSubmissionsContent>
				{Array.from({ length: 3 }).map((_, i) => (
					<QuestionCardSkeleton key={i}>
						<SkeletonLine
							width="80%"
							height="20px"
							rounded
							mb="15px"
						/>
						<SkeletonLine
							width="100%"
							height="14px"
							rounded
							mb="10px"
						/>
						<SkeletonLine
							width="90%"
							height="14px"
							rounded
							mb="10px"
						/>
						<SkeletonLine
							width="60%"
							height="14px"
							rounded
							mb="10px"
						/>
						<SkeletonLine
							width="40%"
							height="14px"
							rounded
							mb="0"
						/>
					</QuestionCardSkeleton>
				))}
			</QuizSubmissionsContent>
		</QuizSubmissionsContainer>
	);
}

export function SkeletonQuizSubmissionDetails() {
	return (
		<>
			{Array.from({ length: 3 }).map((_, i) => (
				<QuestionCardSkeleton key={i}>
					<SkeletonLine width="80%" height="20px" rounded mb="15px" />
					<SkeletonLine
						width="100%"
						height="14px"
						rounded
						mb="10px"
					/>
					<SkeletonLine width="90%" height="14px" rounded mb="10px" />
					<SkeletonLine width="60%" height="14px" rounded mb="10px" />
					<SkeletonLine width="40%" height="14px" rounded mb="0" />
				</QuestionCardSkeleton>
			))}
		</>
	);
}

export const QuizQuestionsContainer = styled.div`
	display: flex;
	width: 100%;
	height: 100%;
`;

export const QuizQuestionsContent = styled.div`
	flex: 3;
	display: flex;
	align-items: center;
	padding: 20px 0;
	flex-direction: column;
	overflow-y: auto;
`;

export const QuizQuestionDiv = styled.div`
	width: 90%;
	background-color: #f9f9f9;
	margin: 10px;
	padding: 25px;
	border-radius: 12px;
	border: 1px solid #eee;
`;

export const QuizInfoSidebar = styled.div`
	flex: 2;
	background-color: var(--color-background-secondary);
	padding: 30px;
	display: flex;
	flex-direction: column;
	border-left: 1px solid #eee;
`;

export function SkeletonQuizQuestions() {
	return (
		<QuizQuestionsContainer>
			<QuizQuestionsContent>
				<SkeletonLine width="50%" height="24px" rounded mb="20px" />
				{Array.from({ length: 4 }).map((_, i) => (
					<QuizQuestionDiv key={i}>
						<SkeletonLine
							width="70%"
							height="18px"
							rounded
							mb="20px"
						/>
						{Array.from({ length: 4 }).map((_, j) => (
							<SkeletonLine
								key={j}
								width="85%"
								height="14px"
								rounded
								mb="8px"
							/>
						))}
					</QuizQuestionDiv>
				))}
			</QuizQuestionsContent>
			<QuizInfoSidebar>
				<SkeletonLine width="60%" height="32px" rounded mb="20px" />
				<SkeletonLine width="40%" height="18px" rounded mb="5px" />
				<SkeletonLine width="80%" height="18px" rounded mb="20px" />
				<SkeletonLine width="50%" height="14px" rounded mb="5px" />
				<SkeletonLine width="70%" height="14px" rounded mb="30px" />
				<SkeletonLine width="60%" height="20px" rounded mb="0" />
			</QuizInfoSidebar>
		</QuizQuestionsContainer>
	);
}

export default function Skeleton({ variant = "line", ...props }) {
	switch (variant) {
		case "page":
			return <SkeletonPage {...props} />;
		case "table":
			return <SkeletonTable {...props} />;
		case "profile":
			return <SkeletonProfileLayout {...props} />;
		case "grid":
			return <SkeletonGrid {...props} />;
		case "quiz-session":
			return <SkeletonQuizSession {...props} />;
		case "quiz-result":
			return <SkeletonQuizResult {...props} />;
		case "announcements":
			return <SkeletonAnnouncements {...props} />;
		case "students":
			return <SkeletonStudents {...props} />;
		case "classes":
			return <SkeletonClasses {...props} />;
		case "quiz-submissions":
			return <SkeletonQuizSubmissions {...props} />;
		case "quiz-questions":
			return <SkeletonQuizQuestions {...props} />;
		case "list":
			return <SkeletonList {...props} />;
		case "card":
			return <SkeletonCard {...props} />;
		case "row":
			return <SkeletonRow {...props} />;
		case "avatar":
			return <SkeletonAvatar {...props} />;
		case "block":
			return <SkeletonBlock {...props} />;
		default:
			return <SkeletonLine {...props} />;
	}
}
