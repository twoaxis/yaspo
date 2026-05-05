import { useContext, useState } from "react"
import { useNavigate } from "react-router-dom";
import ChooseTenantType from "../single-class/ChooseTenant";
import ChoosePlan from "../single-class/ChoosePlan";
import PaymentStep from "../single-class/PaymentStep";
import ChooseClassName from "../single-class/ChooseClassName";
import TenantService from "../../../services/tenant.service";
import AuthService from "../../../services/auth.service";
import UserContext from "../../../context/UserContext";
import { decodeToken } from "../../../util/token.util";
import { trackEvent } from "../../../lib/analytics";

export default function OnboardingFlow() {

	const tenantService = new TenantService();
	const authService = new AuthService();

	const navigate = useNavigate()

	const userContext = useContext(UserContext);

	const [ progression, setProgression ] = useState(0);
	const [ type, setType ] = useState();
	const [ plan, setPlan ] = useState();
	const [ card, setCard ] = useState(null);

	const setTenantType = (type) => {
		setType(type);
		setProgression(1);
	}

	const setPlanType = (plan) => {
		setPlan(plan);
		setProgression(2);
	}

	const handlePayment = (cardDetails) => {
		setCard(cardDetails);
		setProgression(3);
	}

	const onBack = () => {
		setProgression(progression - 1);
	}

	const submit = async (e, name) => {	
		e.preventDefault();
		
		try {
			if(type === "SINGLE_CLASS") {
				await tenantService.createSingleClass(plan, name, card);
			}
			else if(type === "ORGANIZATION") {
				await tenantService.createOrganization(plan, name, card);
			}

			const token = await authService.forceRefresh();
			userContext.setUser(decodeToken(token));

			trackEvent("onboarding_complete", { type, plan });

			navigate("/");
		}
		catch(error) {
			alert("An error occured.");
		}
	}

	return (
		<>
			{ progression === 0 && <ChooseTenantType setTenantType={setTenantType} /> }
			{ progression === 1 && <ChoosePlan type={type} setPlan={setPlanType} onBack={onBack}/> }
			{ progression === 2 && <PaymentStep plan={plan} onSubmit={handlePayment} onBack={onBack} /> }
			{ progression === 3 && <ChooseClassName type={type} submit={submit} onBack={onBack} /> }
		</>
	)
}