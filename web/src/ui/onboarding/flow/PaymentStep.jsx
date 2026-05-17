import styled from "styled-components";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faArrowLeft } from "@fortawesome/free-solid-svg-icons";
import { useState } from "react";
import Button from "../../common/input/Button";
import ErrorNotice from "../../common/notice/Error";

const Main = styled.div`
	background: #ffffff;
	position: relative;
	font-family: "Sen", sans-serif;
`;

const Header = styled.div`
	margin-top: 37px;
	display: flex;
	align-items: center;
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

const Content = styled.form`
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	margin-top: 60px;
	gap: 15px;
`;

const Title = styled.h2`
	font-size: 40px;
	font-weight: 500;
	color: #000000;
	margin-bottom: 10px;
`;

const PlanSummary = styled.div`
	background: #f3f3f3;
	border: 1px solid #ccc;
	border-radius: 10px;
	padding: 15px 25px;
	width: 452px;
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 10px;
`;

const PlanName = styled.span`
	font-weight: 600;
	color: #a72222;
`;

const PlanPrice = styled.span`
	font-weight: 700;
	font-size: 18px;
`;

const Input = styled.input`
	width: 452px;
	height: 50px;
	border-radius: 10px;
	border: 1px solid #000;
	padding-left: 15px;
	font-size: 16px;
	font-family: "Sen", sans-serif;
	&::placeholder {
		color: #999;
	}
`;

const Row = styled.div`
	display: flex;
	gap: 12px;
	width: 452px;
`;

const SmallInput = styled(Input)`
	flex: 1;
	width: auto;
`;

const PayButton = styled(Button)`
	width: 351px;
	height: 52px;
	margin-top: 20px;
	background-color: #a72222;
	color: #ffffff;
	font-size: 16px;
	font-weight: 400;
	border: none;
	border-radius: 10px;
	cursor: pointer;
	transition: 0.2s;
	&:hover {
		background-color: #7f1414;
	}
	&:disabled {
		background-color: #ccc;
		cursor: not-allowed;
	}
`;

const InfoText = styled.p`
	font-size: 13px;
	color: #666;
	margin-top: 10px;
	text-align: center;
	max-width: 400px;
`;

const planPrices = {
	basic: 9.99,
	pro: 19.99,
	premium: 49.99,
	starter: 99.99,
	growth: 199.99,
	enterprise: 499.99
};

export default function PaymentStep({ type, plan, submit, onBack, apiError }) {
	const [cardDetails, setCardDetails] = useState({
		number: "",
		expiry: "",
		cvv: "",
		name: ""
	});

	const [loading, setLoading] = useState(false);
	const [localError, setLocalError] = useState("");

	const formatCardNumber = (value) => {
		return value.replace(/\D/g, '').substring(0, 16);
	};

	const formatExpiry = (value) => {
		const v = value.replace(/\D/g, '');
		if (v.length >= 2) {
			return v.substring(0, 2) + '/' + v.substring(2, 6);
		}
		return v;
	};

	const handleChange = (e) => {
		let { name, value } = e.target;
		
		if (name === "number") value = formatCardNumber(value);
		if (name === "expiry") value = formatExpiry(value).substring(0, 7);
		if (name === "cvv") value = value.replace(/\D/g, '').substring(0, 3);

		setCardDetails(prev => ({ ...prev, [name]: value }));
		setLocalError("");
	};

	const handleFormSubmit = async (e) => {
		e.preventDefault();
		setLocalError("");
		setLoading(true);

		if (cardDetails.number.length !== 16) {
			setLocalError("Please enter a valid 16-digit card number.");
			setLoading(false);
			return;
		}

		const paymentPayload = {
			cardNumber: cardDetails.number,
			expiry: cardDetails.expiry,
			cvv: cardDetails.cvv,
			cardHolderName: cardDetails.name
		};

		await submit(e, paymentPayload);
		setLoading(false);
	};

	const normalizedPlan = plan?.toLowerCase();
	const price = planPrices[normalizedPlan] || 0;

	return (
		<Main>
			<Header>
				<BackArrow onClick={onBack}>
					<FontAwesomeIcon icon={faArrowLeft} />
				</BackArrow>
			</Header>
			<Content onSubmit={handleFormSubmit}>
				<Title>Payment Details</Title>
				
				{(localError || apiError) && (
					<ErrorNotice style={{ width: '452px', marginBottom: '10px' }}>
						{localError || apiError}
					</ErrorNotice>
				)}

				<PlanSummary>
					<div>
						Selected Plan: <PlanName>{plan}</PlanName>
					</div>
					<PlanPrice>${price}/mo</PlanPrice>
				</PlanSummary>

				<Input 
					name="name" 
					placeholder="Cardholder Name" 
					value={cardDetails.name} 
					onChange={handleChange} 
					required 
				/>

				<Input 
					name="number" 
					placeholder="Card Number (16 digits)" 
					value={cardDetails.number} 
					onChange={handleChange} 
					required 
				/>

				<Row>
					<SmallInput 
						name="expiry" 
						placeholder="MM/YYYY" 
						value={cardDetails.expiry} 
						onChange={handleChange} 
						required 
					/>
					<SmallInput 
						name="cvv" 
						placeholder="CVV" 
						type="password"
						value={cardDetails.cvv} 
						onChange={handleChange} 
						required 
					/>
				</Row>

				<PayButton disabled={loading}>
					{loading ? "Processing..." : `Complete Payment - $${price}`}
				</PayButton>
				
				<InfoText>
					This is a mock payment for demonstration. No real transaction will occur.
				</InfoText>
			</Content>
		</Main>
	);
}
