import { useState, useMemo } from "react";
import styled from "styled-components";
import Button from "../../../../common/input/Button";

const Wrapper = styled.div``;

const Header = styled.div`
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
  align-items: center;
`;

const Label = styled.label`
  font-size: 15px;
`;

const DropdownWrapper = styled.div`
  position: relative;
  width: 120px;
`;

const Selected = styled.div`
  padding: 8px 30px 8px 10px;
  border: 1px solid #ccc;
  border-radius: 6px;
  cursor: pointer;
  background: #fff;
  font-size: 12px;
  position: relative;

  &:after {
    content: "▼";
    position: absolute;
    right: 10px;
    top: 50%;
    transform: translateY(-50%);
    pointer-events: none;
    font-size: 12px;
    color: #555;
  }
`;

const Options = styled.ul`
  position: absolute;
  top: 100%;
  left: 0;
  width: 100%;
  max-height: 180px;
  overflow-y: auto;
  margin: 0;
  padding: 0;
  list-style: none;
  border: 1px solid #ccc;
  border-radius: 6px;
  background: #fff;
  z-index: 10;
  font-size: 13px;
`;

const Option = styled.li`
  padding: 8px 10px;
  border-bottom: 1px solid #eee;
  cursor: pointer;
  &:last-child {
    border-bottom: none;
  }
  &:hover {
    background: #f0f0f0;
  }
  color: ${({ disabled }) => (disabled ? "#ccc" : "#000")};
  pointer-events: ${({ disabled }) => (disabled ? "none" : "auto")};
`;

const Week = styled.div`
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  font-size: 10px;
  color: #aaa;
  text-align: center;
  margin-bottom: 10px;
`;

const Days = styled.div`
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 10px;
`;

const Day = styled.div`
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;

  cursor: ${({ disabled }) => (disabled ? "not-allowed" : "pointer")};
  background: ${({ active }) =>
    active ? "var(--color-primary)" : "transparent"};
  color: ${({ active, disabled }) =>
    disabled ? "#ccc" : active ? "#fff" : "#000"};
`;

const Footer = styled.div`
  display: flex;
  justify-content: flex-end;
  margin-top: 20px;
`;

const MONTHS = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

const TIMES = [
  "08:00 AM",
  "09:00 AM",
  "10:00 AM",
  "11:00 AM",
  "12:00 PM",
  "01:00 PM",
  "02:00 PM",
  "03:00 PM",
  "04:00 PM",
  "05:00 PM",
  "06:00 PM",
  "07:00 PM",
  "08:00 PM",
  "09:00 PM",
];

const daysInMonth = (year, month) => new Date(year, month + 1, 0).getDate();

export default function DateModal({ onSet }) {
  const today = new Date();

  const [year, setYear] = useState(today.getFullYear());
  const [month, setMonth] = useState(today.getMonth());
  const [day, setDay] = useState(today.getDate());
  const [time, setTime] = useState(TIMES[1]);

  const [openDropdown, setOpenDropdown] = useState(null);

  const YEARS = useMemo(
    () => Array.from({ length: 6 }, (_, i) => today.getFullYear() + i),
    [today]
  );

  const totalDays = daysInMonth(year, month);

  const isPastDay = (d) => {
    const selected = new Date(year, month, d);
    return selected < new Date(today.setHours(0, 0, 0, 0));
  };

  const handleSet = () => {
    onSet({
      date: `${day}/${month + 1}/${year}`, 
      fullDataAndTime: `${day}/${month + 1}/${year} ${time}`, 
    });
  };

  const toggleDropdown = (name) => {
    setOpenDropdown(openDropdown === name ? null : name);
  };

  return (
    <Wrapper>
      <Header>
        <DropdownWrapper>
          <Selected onClick={() => toggleDropdown("year")}>
            {year || "Select Year"}
          </Selected>
          {openDropdown === "year" && (
            <Options>
              {YEARS.map((y) => (
                <Option
                  key={y}
                  onClick={() => {
                    setYear(y);
                    setOpenDropdown(null);
                  }}
                >
                  {y}
                </Option>
              ))}
            </Options>
          )}
        </DropdownWrapper>

        <DropdownWrapper>
          <Selected onClick={() => toggleDropdown("month")}>
            {MONTHS[month] || "Select Month"}
          </Selected>
          {openDropdown === "month" && (
            <Options>
              {MONTHS.map((m, i) => (
                <Option
                  key={m}
                  onClick={() => {
                    setMonth(i);
                    setOpenDropdown(null);
                  }}
                >
                  {m}
                </Option>
              ))}
            </Options>
          )}
        </DropdownWrapper>

        <Label>Time:</Label>

        <DropdownWrapper>
          <Selected onClick={() => toggleDropdown("time")}>
            {time || "Select Time"}
          </Selected>
          {openDropdown === "time" && (
            <Options>
              {TIMES.map((t) => (
                <Option
                  key={t}
                  onClick={() => {
                    setTime(t);
                    setOpenDropdown(null);
                  }}
                >
                  {t}
                </Option>
              ))}
            </Options>
          )}
        </DropdownWrapper>
      </Header>

      <Week>
        {["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"].map((d) => (
          <span key={d}>{d}</span>
        ))}
      </Week>

      <Days>
        {Array.from({ length: totalDays }).map((_, i) => {
          const d = i + 1;
          const disabled = isPastDay(d);

          return (
            <Day
              key={d}
              active={day === d}
              disabled={disabled}
              onClick={() => setDay(d)}
            >
              {d}
            </Day>
          );
        })}
      </Days>

      <Footer>
        <Button onClick={handleSet}>Set</Button>
      </Footer>
    </Wrapper>
  );
}
