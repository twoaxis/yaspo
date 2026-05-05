import React, { useState, useEffect } from "react";
import styled from "styled-components";
import TenantService from "../../../../services/tenant.service";
import Button from "../../../common/input/Button";
import SecondaryButton from "../../../common/input/SecondaryButton";

const Container = styled.div`
	font-family: "Sen", sans-serif;
`;

const Section = styled.div`
	margin-bottom: 30px;
	background: #fff;
	padding: 20px;
	border-radius: 8px;
	border: 1px solid #ddd;
`;

const Title = styled.h3`
	margin-top: 0;
	margin-bottom: 15px;
	color: #333;
`;

const Row = styled.div`
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 10px;
`;

const Label = styled.span`
	font-weight: bold;
	color: #555;
`;

const Value = styled.span`
	color: #000;
`;

const Input = styled.input`
	padding: 8px;
	border: 1px solid #ccc;
	border-radius: 4px;
	margin-right: 10px;
`;

export default function BillingTab() {
	const tenantService = new TenantService();
	const [billingData, setBillingData] = useState(null);
	const [loading, setLoading] = useState(true);

	const [isEditingCard, setIsEditingCard] = useState(false);
	const [newCard, setNewCard] = useState({ cardNumber: '', expiry: '', cvv: '', cardholderName: '' });
	const [error, setError] = useState('');

	useEffect(() => {
		loadData();
	}, []);

	const loadData = async () => {
		setLoading(true);
		try {
			const data = await tenantService.getBillingDetails();
			setBillingData(data);
		} catch (e) {
			console.error(e);
		}
		setLoading(false);
	};

	const handleUpdateCard = async () => {
		try {
			setError('');
			await tenantService.updatePaymentCard(newCard);
			setIsEditingCard(false);
			loadData();
		} catch (e) {
			setError(e.response?.data?.message || 'Failed to update card.');
		}
	};

	const handleCancel = async () => {
		if (window.confirm("Are you sure you want to cancel your subscription?")) {
			try {
				await tenantService.cancelSubscription();
				loadData();
			} catch (e) {
				alert("Failed to cancel subscription.");
			}
		}
	};

	const handleUpgrade = async () => {
		const newPlan = billingData.plan === "Basic" ? "Pro" : (billingData.plan === "Pro" ? "Premium" : "Premium");
		if (window.confirm(`Upgrade to ${newPlan}?`)) {
			try {
				await tenantService.updatePlan(newPlan);
				loadData();
			} catch (e) {
				alert("Failed to upgrade.");
			}
		}
	};

	if (loading) return <p>Loading billing details...</p>;
	if (!billingData) return <p>Failed to load billing details.</p>;

	return (
		<Container>
			<Section>
				<Title>Subscription Plan</Title>
				<Row>
					<Label>Current Plan:</Label>
					<Value>{billingData.plan}</Value>
				</Row>
				<Row>
					<Label>Status:</Label>
					<Value>{billingData.isCancelled ? <span style={{color: 'red'}}>Cancelled</span> : <span style={{color: 'green'}}>Active</span>}</Value>
				</Row>
				<Row>
					<Label>Next Payment Due:</Label>
					<Value>{new Date(billingData.nextPaymentDate).toLocaleDateString()}</Value>
				</Row>
				{!billingData.isCancelled && (
					<div style={{ marginTop: '20px', display: 'flex', gap: '10px' }}>
						<Button onClick={handleUpgrade} disabled={billingData.plan === "Premium"}>Upgrade Plan</Button>
						<SecondaryButton onClick={handleCancel} style={{ color: 'red', borderColor: 'red' }}>Cancel Subscription</SecondaryButton>
					</div>
				)}
			</Section>

			<Section>
				<Title>Payment Method</Title>
				{isEditingCard ? (
					<div>
						<div style={{ marginBottom: '10px' }}>
							<Input placeholder="Card Number" value={newCard.cardNumber} onChange={e => setNewCard({...newCard, cardNumber: e.target.value})} />
						</div>
						<div style={{ marginBottom: '10px' }}>
							<Input placeholder="MM/YYYY" value={newCard.expiry} onChange={e => setNewCard({...newCard, expiry: e.target.value})} />
							<Input placeholder="CVV" value={newCard.cvv} onChange={e => setNewCard({...newCard, cvv: e.target.value})} />
						</div>
						<div style={{ marginBottom: '10px' }}>
							<Input placeholder="Cardholder Name" value={newCard.cardholderName} onChange={e => setNewCard({...newCard, cardholderName: e.target.value})} />
						</div>
						{error && <p style={{ color: 'red' }}>{error}</p>}
						<Button onClick={handleUpdateCard}>Save</Button>
						<SecondaryButton onClick={() => setIsEditingCard(false)} style={{ marginLeft: '10px' }}>Cancel</SecondaryButton>
					</div>
				) : (
					<div>
						{billingData.card ? (
							<>
								<Row>
									<Label>Card Number:</Label>
									<Value>**** **** **** {billingData.card.cardNumber.slice(-4)}</Value>
								</Row>
								<Row>
									<Label>Name on Card:</Label>
									<Value>{billingData.card.cardholderName}</Value>
								</Row>
								<Row>
									<Label>Expires:</Label>
									<Value>{billingData.card.expiry}</Value>
								</Row>
							</>
						) : (
							<p>No card on file.</p>
						)}
						{!billingData.isCancelled && (
							<Button onClick={() => setIsEditingCard(true)} style={{ marginTop: '10px' }}>Update Card</Button>
						)}
					</div>
				)}
			</Section>
		</Container>
	);
}
