import React from "react";
import styled from "styled-components";
import Button from "../../../../common/input/Button";
import { faPlus, faTable } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { useNavigate } from "react-router-dom";
import GradesService from "../../../../../services/grades.service";
import { useEffect, useState } from "react";
import AddSheetModal from "./AddSheetModal";
import { ProfileListBody, SkeletonTable } from "../../../../common/skeleton/Skeleton";
import EmptyState from "../../../../common/notice/EmptyState";

export const Container = styled.div`
	height: 100vh;
	display: flex;
	flex-direction: column;
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;
export const Title = styled.p`
	font-size: 30px;
`;
export const Content = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
`;
export const List = styled.ul`
	border: solid 1px black;
	border-radius: 10px;
	list-style: none;
	margin-top: 20px;
`;
export const ListItem = styled.li`
	display: block;
	font-size: 14px;
	padding: 15px 30px;
	border-bottom: solid 1px black;
	cursor: pointer;
	text-decoration: none;
	color: black;
	&:last-child {
		border-bottom: none;
	}
`;

const SpecifiedButton = styled("button")`
	width: 34px;
	height: 34px;
	border-radius: 9px;
	border: 1px solid var(--color-border);
	background: var(--color-primary);
	color: white;
	display: grid;
	place-items: center;
	cursor: pointer;
`;
export default function GradeSheets() {
	const navigate = useNavigate();
	const [sheets, setSheets] = useState([]);
	const [openAddSheetModal, setOpenAddSheetModal] = useState(false);
	const [loading, setloading] = useState(true);
	const gradeService = new GradesService();

	useEffect(() => {
		(async () => {
			try {
				const data = await gradeService.GetGradeSheets();
				setSheets(data);
				setloading(false);
			} catch (error) {
				console.error("Failed to fetch grade sheets:", error);
			}
		})();
	}, []);

	return (
		<>
			<Container>
				<Content>
					<Title>Grade Sheets</Title>
					<SpecifiedButton onClick={() => setOpenAddSheetModal(true)} aria-label="Add Grade Sheet">
						<FontAwesomeIcon icon={faPlus} size={18} />
					</SpecifiedButton>
					{openAddSheetModal && (
						<AddSheetModal
							onDismiss={() => setOpenAddSheetModal(false)}
							onAddSheet={(data) => setSheets(data)}
						/>
					)}
				</Content>
				{loading ? (
					<ProfileListBody padding="20px 0">
						<SkeletonTable rows={13} />
					</ProfileListBody>
				) : sheets.length === 0 ? (
					<EmptyState message="No grade sheets" icon={faTable} />
				) : (
					<List>
						{sheets.map((sheet) => (
							<ListItem
								key={sheet.id}
								onClick={() => navigate(`${sheet.id}`)}
							>
								{sheet.name}
							</ListItem>
						))}
					</List>
				)}
			</Container>
		</>
	);
}
