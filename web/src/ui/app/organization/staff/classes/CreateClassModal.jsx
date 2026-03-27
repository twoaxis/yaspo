import React, { useState } from "react";
import styled from "styled-components";
import Modal from "../../../../common/prompts/Modal";
import ClassesService from "../../../../../services/classes.service";

const Form = styled.form`
  display: flex;
  flex-direction: column;
  gap: 15px;
  width: 100%;
`;

const InputGroup = styled.div`
  display: flex;
  flex-direction: column;
  gap: 5px;
`;

const Label = styled.label`
  font-weight: 500;
  color: #333;
`;

const Input = styled.input`
  padding: 10px;
  border: 1px solid #ccc;
  border-radius: 4px;
  font-size: 16px;
`;

const Button = styled.button`
  padding: 10px 15px;
  background-color: #a72222;
  color: white;
  border: none;
  border-radius: 4px;
  font-size: 16px;
  cursor: pointer;
  margin-top: 10px;

  &:hover {
    background-color: #8b1c1c;
  }

  &:disabled {
    background-color: #ccc;
    cursor: not-allowed;
  }
`;

const ErrorMsg = styled.div`
  color: #a72222;
  font-size: 14px;
  margin-bottom: 10px;
`;

export default function CreateClassModal({ onClose, onSuccess }) {
  const [name, setName] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!name.trim()) return;

    setLoading(true);
    setError(null);

    try {
      const service = new ClassesService();
      await service.createClass({ name });
      onSuccess();
    } catch (err) {
      setError(err.response?.data?.message || "Failed to create class");
      setLoading(false);
    }
  };

  return (
    <Modal title="Create New Class" onClose={onClose}>
      <Form onSubmit={handleSubmit}>
        {error && <ErrorMsg>{error}</ErrorMsg>}

        <InputGroup>
          <Label htmlFor="className">Class Name</Label>
          <Input
            id="className"
            type="text"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g. Mathematics 101"
            required
            autoFocus
          />
        </InputGroup>

        <Button type="submit" disabled={loading || !name.trim()}>
          {loading ? "Creating..." : "Create Class"}
        </Button>
      </Form>
    </Modal>
  );
}
