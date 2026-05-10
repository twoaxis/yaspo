import { useState, useEffect, useContext } from "react";
import styled from "styled-components";
import TenantService from "../../../../../services/tenant.service";
import UserContext from "../../../../../context/UserContext";
import Button from "../../../../common/input/Button";
import Modal from "../../../../common/prompts/Modal";
import SuccessNotice from "../../../../common/notice/Success";
import ErrorNotice from "../../../../common/notice/Error";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faCreditCard, faCalendarAlt, faLayerGroup, faUser, faLock, faCheckCircle, faExclamationTriangle } from "@fortawesome/free-solid-svg-icons";

const TabTitle = styled.p`
	margin-bottom: 25px;
	font-size: 26px;
	font-weight: 500;
	color: #000;
`;

const Section = styled.div`
	background: #ffffff;
	border-radius: 10px;
	padding: 20px;
	border: 1px solid #ccc;
	margin-bottom: 25px;
`;

const SectionTitle = styled.h3`
	font-size: 18px;
	font-weight: 500;
	margin-bottom: 20px;
	color: #000;
	display: flex;
	align-items: center;
	gap: 10px;
`;

const InfoGrid = styled.div`
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
	gap: 20px;
`;

const InfoBox = styled.div`
	display: flex;
	flex-direction: column;
	gap: 4px;
`;

const Label = styled.span`
	font-size: 13px;
	color: #545454;
	font-weight: 400;
`;

const Value = styled.span`
	font-size: 15px;
	color: #000;
	font-weight: 500;
`;

const Badge = styled.span`
	background: #a72222;
	color: #ffffff;
	padding: 2px 10px;
	border-radius: 5px;
	font-size: 12px;
	font-weight: 400;
`;

const PlanGrid = styled.div`
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
	gap: 15px;
	margin-top: 15px;
`;

const PlanCard = styled.div`
	border: 1px solid ${props => props.active ? '#a72222' : '#ccc'};
	border-radius: 10px;
	padding: 15px;
	cursor: pointer;
	transition: 0.2s;
	background: ${props => props.active ? '#fff5f5' : '#fff'};
	&:hover {
		border-color: #a72222;
	}
`;

const PlanName = styled.div`
	font-weight: 600;
	font-size: 15px;
	margin-bottom: 5px;
	color: ${props => props.active ? '#a72222' : '#000'};
`;

const PlanPrice = styled.div`
	font-size: 16px;
	font-weight: 700;
	color: #000;
`;

const StyledInput = styled.input`
	width: 100%;
	height: 40px;
	padding: 0 10px;
	border: 1px solid #ccc;
	border-radius: 5px;
	font-size: 14px;
	margin-top: 5px;
	font-family: "Sen", sans-serif;
	&:focus {
		outline: none;
		border-color: #a72222;
	}
`;

const ActionButton = styled(Button)`
	height: 40px;
	font-size: 14px;
	padding: 0 20px;
	background-color: #a72222;
	border-radius: 5px;
	border: none;
	&:hover {
		background-color: #8b1c1c;
	}
`;

const DangerButton = styled(ActionButton)`
	background-color: #ffffff;
	color: #a72222;
	border: 1px solid #a72222;
	&:hover {
		background-color: #fff0f0;
	}
`;

const CardUpdateForm = styled.form`
	display: flex;
	flex-direction: column;
	gap: 15px;
`;

const Row = styled.div`
	display: grid;
	grid-template-columns: 1fr 1fr;
	gap: 15px;
`;

const SINGLE_CLASS_PLANS = ["BASIC", "PRO", "PREMIUM"];
const ORGANIZATION_PLANS = ["STARTER", "GROWTH", "ENTERPRISE"];

const planPrices = {
	BASIC: 9.99,
	PRO: 19.99,
	PREMIUM: 49.99,
	STARTER: 99,
	GROWTH: 249,
	ENTERPRISE: 499
};

const getPlanPrice = (plan) => {
	if (!plan) return 0;
	return planPrices[plan.toUpperCase()] || 0;
};

export default function BillingTab() {
	const { user } = useContext(UserContext);
	const [billing, setBilling] = useState(null);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState("");
	const [success, setSuccess] = useState("");
	
	const [showCardModal, setShowCardModal] = useState(false);
	const [showPlanModal, setShowPlanModal] = useState(false);
	const [showCancelModal, setShowCancelModal] = useState(false);

	const [newCard, setNewCard] = useState({ number: "", expiry: "", cvv: "", name: "" });
	const [selectedPlan, setSelectedPlan] = useState("");

	const tenantService = new TenantService();

	const fetchBilling = async () => {
		try {
			const data = await tenantService.getBillingInfo();
			setBilling(data);
			setSelectedPlan(data?.plan || "");
		} catch (err) {
			setError("Failed to load billing information.");
		} finally {
			setLoading(false);
		}
	};

	useEffect(() => {
		fetchBilling();
	}, []);

	const handleCardUpdate = async (e) => {
		e.preventDefault();
		setError("");
		setSuccess("");
		try {
			const payload = {
				cardNumber: newCard.number,
				expiry: newCard.expiry,
				cvv: newCard.cvv,
				cardHolderName: newCard.name
			};
			await tenantService.updateCard(payload);
			setSuccess("Card updated successfully.");
			setShowCardModal(false);
			fetchBilling();
		} catch (err) {
			setError(err.response?.data?.message || "Failed to update card.");
		}
	};

	const handlePlanChange = async () => {
		setError("");
		setSuccess("");
		try {
			await tenantService.changePlan(selectedPlan);
			setSuccess("Subscription plan updated.");
			setShowPlanModal(false);
			fetchBilling();
		} catch (err) {
			setError(err.response?.data?.message || "Failed to change plan.");
		}
	};

	const handleCancel = async () => {
		setError("");
		setSuccess("");
		try {
			await tenantService.cancelSubscription();
			setSuccess("Subscription cancelled. It will remain active until the end of the period.");
			setShowCancelModal(false);
			fetchBilling();
		} catch (err) {
			setError("Failed to cancel subscription.");
		}
	};

	if (loading) return <p>Loading billing info...</p>;
	if (!billing) return error ? <ErrorNotice style={{marginBottom: '20px', width: '100%'}}>{error}</ErrorNotice> : null;

	const availablePlans = user?.tenant?.type === "ORGANIZATION" ? ORGANIZATION_PLANS : SINGLE_CLASS_PLANS;

	return (
		<>
			<TabTitle>Billing & Subscription</TabTitle>
			
			{success && <SuccessNotice style={{marginBottom: '20px', width: '100%'}}>{success}</SuccessNotice>}
			{error && <ErrorNotice style={{marginBottom: '20px', width: '100%'}}>{error}</ErrorNotice>}

			<Section>
				<SectionTitle><FontAwesomeIcon icon={faCheckCircle} color="#a72222" /> Current Subscription</SectionTitle>
				<InfoGrid>
					<InfoBox>
						<Label>Plan</Label>
						<Value><Badge>{billing.plan}</Badge></Value>
					</InfoBox>
					<InfoBox>
						<Label>Status</Label>
						<Value style={{ color: billing.status === 'CANCELED' ? '#a72222' : '#000' }}>
							{billing.status}
						</Value>
					</InfoBox>
					<InfoBox>
						<Label>Next Billing Date</Label>
						<Value>{billing.nextBillingDate ? new Date(billing.nextBillingDate).toLocaleDateString() : 'N/A'}</Value>
					</InfoBox>
				</InfoGrid>
				<div style={{ marginTop: '25px', display: 'flex', gap: '15px' }}>
					<ActionButton onClick={() => setShowPlanModal(true)}>Change Plan</ActionButton>
					{billing.status !== 'CANCELED' && (
						<DangerButton onClick={() => setShowCancelModal(true)}>Cancel Subscription</DangerButton>
					)}
				</div>
			</Section>

			<Section>
				<SectionTitle><FontAwesomeIcon icon={faCreditCard} color="#a72222" /> Payment Method</SectionTitle>
				<InfoGrid>
					<InfoBox>
						<Label>Card Brand</Label>
						<Value>{billing.cardBrand || 'N/A'}</Value>
					</InfoBox>
					<InfoBox>
						<Label>Card Number</Label>
						<Value>•••• •••• •••• {billing.last4 || '••••'}</Value>
					</InfoBox>
					<InfoBox>
						<Label>Expires</Label>
						<Value>{billing.cardExpiry || 'N/A'}</Value>
					</InfoBox>
					<InfoBox>
						<Label>Cardholder</Label>
						<Value>{billing.cardHolderName || 'N/A'}</Value>
					</InfoBox>
				</InfoGrid>
				<div style={{ marginTop: '25px' }}>
					<ActionButton onClick={() => setShowCardModal(true)}>Update Card</ActionButton>
				</div>
			</Section>

			{/* Plan Modal */}
			{showPlanModal && (
				<Modal onDismiss={() => setShowPlanModal(false)} width={600}>
					<SectionTitle>Change Subscription Plan</SectionTitle>
					<p style={{fontSize: '14px', color: '#666', marginBottom: '15px'}}>
						Select a new plan for your {user?.tenant?.type === 'ORGANIZATION' ? 'organization' : 'class'}.
					</p>
					<PlanGrid>
						{availablePlans.map(p => (
							<PlanCard key={p} active={selectedPlan === p} onClick={() => setSelectedPlan(p)}>
								<PlanName active={selectedPlan === p}>{p}</PlanName>
								<PlanPrice>${getPlanPrice(p)}/mo</PlanPrice>
								{billing.plan === p && <div style={{fontSize: '10px', color: '#a72222', fontWeight: 'bold', marginTop: '5px'}}>CURRENT</div>}
							</PlanCard>
						))}
					</PlanGrid>
					<div style={{marginTop: '25px', display: 'flex', justifyContent: 'flex-end', gap: '10px'}}>
						<Button style={{background: '#ccc', color: '#000'}} onClick={() => setShowPlanModal(false)}>Cancel</Button>
						<ActionButton onClick={handlePlanChange} disabled={selectedPlan === billing.plan}>Update Plan</ActionButton>
					</div>
				</Modal>
			)}

			{/* Card Modal */}
			{showCardModal && (
				<Modal onDismiss={() => setShowCardModal(false)} width={500}>
					<SectionTitle>Update Payment Method</SectionTitle>
					<CardUpdateForm onSubmit={handleCardUpdate}>
						<InfoBox>
							<Label>Cardholder Name</Label>
							<StyledInput 
								placeholder="Mohamed Eldahtoury" 
								value={newCard.name} 
								onChange={e => setNewCard({...newCard, name: e.target.value})} 
								required 
							/>
						</InfoBox>
						<InfoBox>
							<Label>Card Number</Label>
							<StyledInput 
								placeholder="1234 1234 1234 1234" 
								value={newCard.number} 
								onChange={e => setNewCard({...newCard, number: e.target.value})} 
								required 
							/>
						</InfoBox>
						<Row>
							<InfoBox>
								<Label>Expiry (MM/YYYY)</Label>
								<StyledInput 
									placeholder="06/2026" 
									value={newCard.expiry} 
									onChange={e => setNewCard({...newCard, expiry: e.target.value})} 
									required 
								/>
							</InfoBox>
							<InfoBox>
								<Label>CVV</Label>
								<StyledInput 
									placeholder="123" 
									type="password"
									value={newCard.cvv} 
									onChange={e => setNewCard({...newCard, cvv: e.target.value})} 
									required 
								/>
							</InfoBox>
						</Row>
						<div style={{marginTop: '20px', display: 'flex', justifyContent: 'flex-end', gap: '10px'}}>
							<Button style={{background: '#ccc', color: '#000'}} onClick={() => setShowCardModal(false)}>Cancel</Button>
							<ActionButton type="submit">Save Card</ActionButton>
						</div>
					</CardUpdateForm>
				</Modal>
			)}

			{/* Cancel Modal */}
			{showCancelModal && (
				<Modal onDismiss={() => setShowCancelModal(false)} width={450}>
					<SectionTitle style={{color: '#a72222'}}><FontAwesomeIcon icon={faExclamationTriangle} /> Cancel Subscription</SectionTitle>
					<p style={{fontSize: '15px', lineHeight: '1.5', margin: '15px 0'}}>
						Are you sure you want to cancel your subscription? Your {user?.tenant?.type === 'ORGANIZATION' ? 'organization' : 'class'} will remain active until <strong>{new Date(billing.nextBillingDate).toLocaleDateString()}</strong>.
					</p>
					<div style={{marginTop: '25px', display: 'flex', justifyContent: 'flex-end', gap: '10px'}}>
						<Button style={{background: '#ccc', color: '#000'}} onClick={() => setShowCancelModal(false)}>Keep Subscription</Button>
						<ActionButton onClick={handleCancel}>Confirm Cancellation</ActionButton>
					</div>
				</Modal>
			)}
		</>
	);
}
