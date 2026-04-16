import styled from "styled-components";
import { useEffect, useState } from "react";
import GradesService from "../../../../../../../services/grades.service";
import { trackEvent } from "../../../../../../../lib/analytics";

const Container = styled.div`
	width: calc(100% - 20px);
	margin-left: 20px;
	padding: 40px;
	box-sizing: border-box;
`;

const Title = styled.p`
	font-size: 30px;
	margin-bottom: 5px;
`;

const Table = styled.div`
	background: white;
	overflow: hidden;
	border: 1px solid black;
	border-radius: 8px;
	margin-top: 25px;
`;

const Row = styled.div`
	display: grid;
	grid-template-columns: 4fr 1.5fr;
	padding: 18px 25px;
	border-bottom: 1px solid var(--color-border);
	cursor: pointer;
	font-size: 14px;
	&:hover {
		background: #f7f7f7;
	}
`;
const Grade = styled.div`
	color: var(--color-primary);
	font-size: 16px;
	text-align: right;
`;

export default function GradesPage() {
	const gradesService = new GradesService();

	const [grades, setGrades] = useState([]);

	useEffect(() => {
		const fetchGrades = async () => {
			try {
				const sheets = await gradesService.GetGradeSheets();

				const formattedGrades = sheets.map((sheet) => ({
					sheetName: sheet.name,
					grade: sheet.grade,
				}));

				setGrades(formattedGrades);
				trackEvent("view_grades", { sheets_count: formattedGrades.length });
			} catch (err) {
				console.error("Error fetching grades:", err);
			}
		};

		fetchGrades();
	}, []);

	return (
		<Container>
			<Title>Grades</Title>

			{grades.length > 0 && (
				<Table>
					{grades.map((item, index) => (
						<Row key={index}>
							<div>{item.sheetName}</div>
							<Grade>{item.grade}</Grade>
						</Row>
					))}
				</Table>
			)}
		</Container>
	);
}
