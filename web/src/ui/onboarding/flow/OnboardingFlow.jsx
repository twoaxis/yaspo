import { useContext, useState } from "react"
import { useNavigate } from "react-router-dom";
import ChooseTenantType from "../single-class/ChooseTenant";
import ChoosePlan from "../single-class/ChoosePlan";
import ChooseClassName from "../single-class/ChooseClassName";
import PaymentStep from "./PaymentStep";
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
	const [ name, setName ] = useState("");
	const [ error, setError ] = useState("");

	const setTenantType = (type) => {
		setType(type);
		setError("");
		setProgression(1);
	}

	const setPlanType = (plan) => {
		setPlan(plan);
		setError("");
		setProgression(2);
	}

	const onChooseName = (e, chosenName) => {
		e.preventDefault();
		setName(chosenName);
		setError("");
		setProgression(3);
	}

	const onBack = () => {
		setError("");
		setProgression(progression - 1);
	}

	const submit = async (e, payment) => {	
		e.preventDefault();
		setError("");
		
		try {
			if(type === "SINGLE_CLASS") {
				await tenantService.createSingleClass(plan, name, payment);
			}
			else if(type === "ORGANIZATION") {
				await tenantService.createOrganization(plan, name, payment);
			}

			const token = await authService.forceRefresh();
			userContext.setUser(decodeToken(token));

			trackEvent("onboarding_complete", { type, plan });

			navigate("/");
		}
		catch(error) {
			setError(error.response?.data?.message || "An error occured during payment validation.");
		}
	}

	return (
		<>
			{ progression === 0 && <ChooseTenantType setTenantType={setTenantType} /> }
			{ progression === 1 && <ChoosePlan type={type} setPlan={setPlanType} onBack={onBack}/> }
			{ progression === 2 && <ChooseClassName type={type} submit={onChooseName} onBack={onBack} /> }
			{ progression === 3 && <PaymentStep type={type} plan={plan} submit={submit} onBack={onBack} apiError={error} /> }
		</>
	)
}