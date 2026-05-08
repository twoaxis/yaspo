import { useState, useContext } from "react";
import styled from "styled-components";
import InfoTab from "./InfoTab";
import BillingTab from "./BillingTab";
import usePermission from "../../../../../hooks/usePermission";
import UserContext from "../../../../../context/UserContext";

const PageContainer = styled.div`
	margin: 20px;
	padding: 40px;
	font-family: "Sen", sans-serif;
`;

const Title = styled("p")`
	font-size: 30px;
	margin-bottom: 20px;
`;
const Container = styled.div`
	width: 100%;
	min-height: 570px;
	background-color: #f3f3f3;
	border-radius: 7px;
	border: 1px solid #ccc;
	padding: 25px 20px;
	display: grid;
	grid-template-columns: 1fr 3fr;
`;
const Tabs = styled.div`
	width: 300px;
	height: 100%;
	display: flex;
	border: 1px solid #ccc;
	border-radius: 7px;
	margin-bottom: 20px;
	background-color: #e5e4e4;
	flex-direction: column;
	overflow: hidden;
`;

const Tab = styled.div`
	height: 60px;
	padding: 20px;
	cursor: pointer;
	font-size: 14px;
	background-color: ${(props) =>
		props.active ? "var(--color-primary)" : "none"};
	margin-bottom: -1px;
	color: ${(props) => (props.active ? "#fff" : "#000")};
	transition: color 0.3s;
`;
const InfoSec = styled.div`
	padding: 0 40px;
`;

export default function Settings() {
	const { user } = useContext(UserContext);
	const { hasPermission } = usePermission();
	const canManageTenant = hasPermission("MANAGE_TENANT");
	const canManageBilling = hasPermission("MANAGE_BILLING");

	const [activeTab, setActiveTab] = useState(canManageTenant ? "Info" : (canManageBilling ? "Billing" : ""));

	const isOrg = user?.tenant?.type === "ORGANIZATION";

	return (
		<PageContainer>
			<Title>{isOrg ? "Organization" : "Class"} Settings</Title>
			<Container>
				<Tabs>
					{canManageTenant && (
						<Tab
							active={activeTab === "Info"}
							onClick={() => setActiveTab("Info")}
						>
							{isOrg ? "Organization Info" : "Class Info"}
						</Tab>
					)}

					{canManageBilling && (
						<Tab
							active={activeTab === "Billing"}
							onClick={() => setActiveTab("Billing")}
						>
							Billing
						</Tab>
					)}
				</Tabs>
				<InfoSec>
					{activeTab === "Info" && canManageTenant && <InfoTab></InfoTab>}
					{activeTab === "Billing" && canManageBilling && (
						<BillingTab />
					)}
				</InfoSec>
			</Container>
		</PageContainer>
	);
}
