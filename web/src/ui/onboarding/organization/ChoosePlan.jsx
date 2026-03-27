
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
	flex-wrap: wrap;
	margin-top: 10px;
`;

const Card = styled.div`
	width: 400px;
	height: 360px;
	border: 1px solid rgba(196, 196, 196, 1);
	border-radius: 10px;
	box-shadow: 0px 0 15px rgba(0, 0, 0, 0.25);
	padding: 24px;
	display: flex;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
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

const CustomPrice = styled.p`
	font-size: 40px;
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
	top: -8px;
	position: relative;
	transition: 0.2s;
	&:hover {
		background-color: #8b1c1c;
	}
`;

export default function ChoosePlan({ setPlan, onBack }) {

	return (
		<Main>
			<Header>
			<BackArrow onClick={onBack}>
				<FontAwesomeIcon icon={faArrowLeft} />
			</BackArrow>
			</Header>
			<Title>Choose your Organization plan.</Title>
			<CardContainer>
			<Card>
				<div style={{ padding: "15px" }}>
				<PlanName>Starter</PlanName>
				<PriceWrapper>
					<Price>$79.99</Price>
					<span>/month</span>
				</PriceWrapper>
				<Features>
					<li>150 Staff Members.</li>
					<li>1000 students.</li>
					<li>Unlimited Classes.</li>
				</Features>
				</div>
				<ChooseButton onClick={()=>setPlan("starter")}>Choose</ChooseButton>
			</Card>

			<Card>
				<div style={{ padding: "15px" }}>
				<PlanName>Premium</PlanName>
				<PriceWrapper>
					<Price>$159.99</Price>
					<span>/month</span>
				</PriceWrapper>
				<Features>
					<li>300 staff members.</li>
					<li>3000 students.</li>
                    <li>Unlimited Classes.</li>
                    <li>AI assistant teacher.</li>
				</Features>
				</div>
				<ChooseButton  onClick={() => setPlan("premium")}>Choose</ChooseButton>
			</Card>

			<Card>
				<div style={{ padding: "15px" }}>
				<PlanName>Custom</PlanName>
				<PriceWrapper>
					<CustomPrice>Contact Us</CustomPrice>
				</PriceWrapper>
                <p>If you need more than 3000 students, contact us for custom plans, pricing, and special support.</p>
				</div>
				<ChooseButton onClick={()=>setPlan("custom")}>Choose</ChooseButton>
			</Card>
			</CardContainer>
		</Main>
	);
}
