import { useState } from "react";
import CreateNewAssignment from "./CreateNewAssignment";
import FinishAssignment from "./FinishAssignment";

export default function AssignmentsPage() {
  const [step, setStep] = useState("create");

  return (
    <>
      {step === "create" && (
        <CreateNewAssignment onFinish={() => setStep("finish")} />
      )}

      {step === "finish" && <FinishAssignment />}
    </>
  );
}
