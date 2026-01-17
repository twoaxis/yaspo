import { useState } from "react";
import CreateNewAssignment from "./CreateNewAssignment";
import FinishAssignment from "./FinishAssignment";
import AssignmentsDisplay from "./AssignmentsDisplay";

export default function AssignmentsPage() {
  const [step, setStep] = useState("assignments");
  return (
	<>
	  {step === "assignments" && (
		<AssignmentsDisplay onNew={() => setStep("create")} />
	  )}

	  {step === "create" && (
		<CreateNewAssignment
		  onFinish={() => setStep("finish")}
		  onCancel={() => setStep("assignments")}
		/>
	  )}

	  {step === "finish" && <FinishAssignment />}
	</>
  );
}
