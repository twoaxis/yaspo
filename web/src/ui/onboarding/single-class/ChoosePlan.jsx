
import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";

import Button from "../../common/input/Button";

const Main = styled.div`
	position: relative;
`;

const BackArrow = styled.button`
	font-size: 30px;
	position: absolute;
	width: 44px;
	height: 44px;
	border: none;
	background: none;
	left: 37px;
	margin-top: 15px;
	cursor: pointer;
`;
const Header = styled.div`
	margin-top: 37px;
	display: flex;
	align-items: center;
`;
const Title = styled.h2`
	font-family: "Sen", sans-serif;
	font-weight: 500;
	font-size: 35px;
	margin: 100px 0 40px;
	text-align: center;
`;
const CardContainer = styled.div`
	display: flex;
	gap: 49px;
	justify-content: center;
	align-items: stretch;
	flex-wrap: wrap;
	margin-top: 10px;
`;

const Card = styled.div`
	width: 400px;
	border: 1px solid rgba(196, 196, 196, 1);
	border-radius: 10px;
	box-shadow: 0px 0 15px rgba(0, 0, 0, 0.25);
	padding: 30px;
	display: flex;
	flex-direction: column;
	background: #fff;

	@media (max-width: 768px) {
		max-width: 90%;
	}
`;
const PlanName = styled.h3`
	font-size: 32px;
	font-weight: 400;
	margin-bottom: 12px;
`;

const PriceWrapper = styled.div`
	display: flex;
	align-items: baseline;
	gap: 4px;
	margin-bottom: 16px;

	span {
	font-size: 20px;
	font-weight: 700;
	}
`;

const Price = styled.p`
	font-size: 72px;
	font-weight: 700;
`;

const Features = styled.ul`
	font-size: 16px;
	font-weight: 400;
	text-align: left;
	margin: 0 0 24px 0;
	padding-left: 20px;

	li {
		margin-bottom: 6px;
	}
`;

const ChooseButton = styled(Button)`
	padding: 12px;
	width: 100%;
	font-size: 16px;
	height: 52px;
	font-weight: 400;
	cursor: pointer;
	margin-top: auto;
	transition: 0.2s;
	&:hover {
		background-color: #8b1c1c;
	}
`;

export default function ChoosePlan({ type, setPlan, onBack }) {

	const isOrg = type === "ORGANIZATION";

	return (
		<Main>
			<Header>
				<BackArrow onClick={onBack}>
					<FontAwesomeIcon icon={faArrowLeft} />
				</BackArrow>
			</Header>
			<Title>Choose your {isOrg ? "Organization" : "Single-Class"} plan.</Title>
			<CardContainer>
				{isOrg ? (
					<>
						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Starter</PlanName>
								<PriceWrapper>
									<Price>$99.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>150 staff members (educators).</li>
									<li>1000 students.</li>
									<li>Unlimited Classes.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("starter")}>Choose</ChooseButton>
						</Card>

						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Growth</PlanName>
								<PriceWrapper>
									<Price>$199.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>300 staff members.</li>
									<li>3000 students.</li>
									<li>Unlimited Classes.</li>
									<li>AI assistant teacher.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("growth")}>Choose</ChooseButton>
						</Card>

						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Enterprise</PlanName>
								<PriceWrapper>
									<Price>$499.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>More than 3000 students.</li>
									<li>Custom plans and pricing.</li>
									<li>Special support.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("enterprise")}>Choose</ChooseButton>
						</Card>
					</>
				) : (
					<>
						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Basic</PlanName>
								<PriceWrapper>
									<Price>$9.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>3 staff members (educators).</li>
									<li>30 students.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("basic")}>Choose</ChooseButton>
						</Card>

						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Pro</PlanName>
								<PriceWrapper>
									<Price>$19.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>10 staff members (admin & educators).</li>
									<li>Add up to 100 students.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("pro")}>Choose</ChooseButton>
						</Card>

						<Card>
							<div style={{ display: "flex", flexDirection: "column", flex: 1, paddingBottom: "24px" }}>
								<PlanName>Premium</PlanName>
								<PriceWrapper>
									<Price>$49.99</Price>
									<span>/month</span>
								</PriceWrapper>
								<Features>
									<li>20 staff members (admin & educators).</li>
									<li>Add up to 300 students.</li>
								</Features>
							</div>
							<ChooseButton onClick={() => setPlan("premium")}>Choose</ChooseButton>
						</Card>
					</>
				)}
			</CardContainer>
		</Main>
	);
}

