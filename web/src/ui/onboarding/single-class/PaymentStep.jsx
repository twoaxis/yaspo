import React, { useState } from 'react';
import styled from 'styled-components';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import { faCreditCard, faSpinner } from '@fortawesome/free-solid-svg-icons';
import Button from '../../common/input/Button';
import SecondaryButton from '../../common/input/SecondaryButton';

const Container = styled.div`
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	padding: 2rem;
	max-width: 400px;
	margin: 0 auto;
	height: 100vh;
`;

const Title = styled.h2`
	font-size: 24px;
	margin-bottom: 24px;
	color: #333;
`;

const InputGroup = styled.div`
	width: 100%;
	margin-bottom: 16px;
`;

const Label = styled.label`
	display: block;
	margin-bottom: 8px;
	font-weight: 500;
	color: #555;
`;

const Input = styled.input`
	width: 100%;
	padding: 12px;
	border: 1px solid #ccc;
	border-radius: 4px;
	font-size: 16px;
	&:focus {
		border-color: #007bff;
		outline: none;
	}
`;

const Row = styled.div`
	display: flex;
	gap: 16px;
	width: 100%;
`;

const ErrorText = styled.p`
	color: #dc3545;
	font-size: 14px;
	margin-bottom: 16px;
`;

const ButtonGroup = styled.div`
	display: flex;
	gap: 16px;
	margin-top: 24px;
	width: 100%;
`;

export default function PaymentStep({ onSubmit, onBack, plan }) {
	const [cardNumber, setCardNumber] = useState('');
	const [expiry, setExpiry] = useState('');
	const [cvv, setCvv] = useState('');
	const [name, setName] = useState('');
	const [error, setError] = useState('');
	const [loading, setLoading] = useState(false);

	const handlePayment = async () => {
		setError('');
		setLoading(true);

		// Simulate 3 seconds payment processing
		await new Promise(resolve => setTimeout(resolve, 3000));

		if (cardNumber === "1234 1234 1234 1234" && expiry === "06/2026" && cvv === "123" && name === "Mohamed Eldahtoury") {
			onSubmit({
				cardNumber,
				expiry,
				cvv,
				cardholderName: name
			});
		} else {
			setError('Payment declined. Please check your details.');
			setLoading(false);
		}
	};

	return (
		<Container>
			<Title><FontAwesomeIcon icon={faCreditCard} /> Payment Details</Title>
			<p style={{marginBottom: "24px", color: "#666"}}>You selected the <strong>{plan}</strong> plan.</p>

			<InputGroup>
				<Label>Card Number</Label>
				<Input
					placeholder="1234 1234 1234 1234"
					value={cardNumber}
					onChange={e => setCardNumber(e.target.value)}
				/>
			</InputGroup>

			<Row>
				<InputGroup>
					<Label>Expiry</Label>
					<Input
						placeholder="MM/YYYY"
						value={expiry}
						onChange={e => setExpiry(e.target.value)}
					/>
				</InputGroup>
				<InputGroup>
					<Label>CVV</Label>
					<Input
						placeholder="123"
						value={cvv}
						onChange={e => setCvv(e.target.value)}
					/>
				</InputGroup>
			</Row>

			<InputGroup>
				<Label>Cardholder Name</Label>
				<Input
					placeholder="Name on card"
					value={name}
					onChange={e => setName(e.target.value)}
				/>
			</InputGroup>

			{error && <ErrorText>{error}</ErrorText>}

			<ButtonGroup>
				<SecondaryButton onClick={onBack} disabled={loading}>Back</SecondaryButton>
				<Button onClick={handlePayment} disabled={loading}>
					{loading ? <><FontAwesomeIcon icon={faSpinner} spin /> Processing...</> : "Pay Now"}
				</Button>
			</ButtonGroup>
		</Container>
	);
}
