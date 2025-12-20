import { useState } from "react";
import styled from "styled-components";
import InfoTab from "./InfoTab";

const PageContainer = styled.div`
	margin-left: 20px;
	padding: 40px;
	font-family: "Sen", sans-serif;
`;

const Title = styled("p")`
	font-size: 30px;
	margin-bottom: 20px;
`;

const Tabs = styled.div`
	width: 300px;
	display: flex;
	border-bottom: 1px solid #ccc;
	margin-bottom: 20px;
`;

const Tab = styled.div`
	padding: 10px 35px;
	cursor: pointer;
	font-size: 14px;
	border-bottom: 2px solid
		${(props) => (props.active ? "var(--color-primary)" : "none")};
	margin-bottom: -1px;
	color: ${(props) => (props.active ? "var(--color-primary)" : "#333")};
	transition: color 0.3s;
`;




export default function Settings() {
	const [activeTab, setActiveTab] = useState("Info");

	return (
		<PageContainer>
			<Title>Class Settings</Title>

			<Tabs>
				<Tab active={activeTab === "Info"} onClick={() => setActiveTab("Info")}>
					Info
				</Tab>
				<Tab
					active={activeTab === "Staff"}
					onClick={() => setActiveTab("Staff")}
				>
					Staff
				</Tab>
				<Tab
					active={activeTab === "Billing"}
					onClick={() => setActiveTab("Billing")}
				>
					Billing
				</Tab>
			</Tabs>

			{activeTab === "Info" && (
				<InfoTab></InfoTab>
			)}

			{activeTab === "Staff" && <p>Staff settings content...</p>}
			{activeTab === "Billing" && <p>Billing settings content...</p>}

		</PageContainer>
	);
}
