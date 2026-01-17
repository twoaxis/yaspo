import { useState } from "react";
import CreateNewAssignment from "./CreateNewAssignment";
import FinishAssignment from "./FinishAssignment";
import { AssignmentsDisplay } from "./AssignmentsDisplay";

export default function AssignmentsPage() {
  const [step, setStep] = useState("create");

  return (
    <>
      {step === "create" && (
        <CreateNewAssignment
          onFinish={() => setStep("finish")}
          onCancel={() => setStep("cancel")}
        />
      )}

      {step === "finish" && <FinishAssignment />}
      {step === "cancel" && <AssignmentsDisplay />}
    </>
  );
}
