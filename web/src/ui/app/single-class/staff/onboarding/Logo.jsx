import styled from "styled-components";

export const LogoStyled = styled("h2")`
  width: 100px;
  height: 56px;
  text-align: center;
  color: #a72222;
  font-family: "Knewave", system-ui;
  font-weight: 400;
  font-style: normal;
  font-size: 35px;
  margin: auto;
  margin-top: 15px;
`;
function Logo() {
  return (
    <>
      <LogoStyled>YASPO</LogoStyled>
    </>
  );
}
export default Logo;
