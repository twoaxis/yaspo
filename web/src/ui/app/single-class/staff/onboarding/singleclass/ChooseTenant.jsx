import styled from "styled-components";
import Logo from "../Logo";
import { useNavigate } from "react-router-dom";
export const LayoutPageStyled = styled("div")`
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 20px;
  margin: auto;
  margin-top: 15px;
`;
export const LayoutHeaderStyled = styled("div")`
  max-width: 656px;
  margin-top: 20px;
  margin-bottom: 18px;
`;
export const HeaderStyled = styled("p")`
  font-family: "Sen", sans-serif;
  font-size: 30px;
  font-weight: 400;
  font-style: normal;
  color: #000000;
  margin-bottom: 20px;
`;
export const LayoutChoosingClassStyled = styled("div")`
  max-width: 898px;
  display: flex;
  flex-flow: row nowrap;
  column-gap: 65px;
  justify-content: center;
`;
export const LayoutImageStyled = styled("div")`
  width: 92.26531219482422px;
  height: 110px;
`;
export const ImageStyled = styled("img")`
  width: 100%;
  height: 100%;
  margin-top: 30px;
`;
export const LayoutHeadingStyled = styled("div")`
  max-width: 174px;
`;
export const HeadingStyled = styled("p")`
  font-family: "Sen", sans-serif;
  font-size: 28px;
  font-weight: 400;
  font-style: normal;
  color: #000000;
  margin-top: 50px;
`;
export const LayoutArticleStyled = styled("div")`
  max-width: 348px;
  align-self: center;
`;
export const ArticleStyled = styled("p")`
  font-family: "Sen", sans-serif;
  font-size: 16px;
  font-weight: 400;
  font-style: normal;
  color: #000000;
`;
export const ListStyled = styled("ul")`
  font-family: "Sen", sans-serif;
  font-size: 16px;
  font-weight: 400;
  font-style: normal;
  color: #000000;
  margin-top: 25px;
  margin-bottom: 35px;
  padding-left: 25px;
`;
export const LayoutButtonStyled = styled("div")`
  width: 300px;
  height: 52px;
  margin-top: 25px;
  margin-bottom: 15px;
`;
export const ButtonStyled = styled("button")`
  border-radius: 10px;
  border: none;
  width: 100%;
  height: 100%;
  background-color: #a72222;
  color: #ffffff;
  font-family: "Sen", sans-serif;
  font-size: 15px;
  font-weight: 400;
  font-style: normal;
  cursor: pointer;
  &:hover {
    background-color: #8b1c1c;
  }
`;
export const LayoutClassStyled = styled("div")`
  border: 1px solid gray;
  border-radius: 10px;
  box-shadow: 2px 2px 5px gray;
  max-width: 380px;
  min-height: 450px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: space-evenly;
  padding: 10px;
`;
export const LiStyled = styled("li")`
  color: #a72222;
`;
function ChooseTenant() {
  const naviagte = useNavigate();
  return (
    <LayoutPageStyled>
      <Logo />
      <LayoutHeaderStyled>
        <HeaderStyled>How do you plan on using YASPO?</HeaderStyled>
      </LayoutHeaderStyled>
      <LayoutChoosingClassStyled>
        <LayoutClassStyled>
          <LayoutImageStyled>
            <ImageStyled src="assets\singleclass.png" alt="icon" />
          </LayoutImageStyled>
          <LayoutHeadingStyled>
            <HeadingStyled>Single Class</HeadingStyled>
          </LayoutHeadingStyled>
          <LayoutArticleStyled>
            <ArticleStyled>
              A simple setup for one class or a small group.
            </ArticleStyled>
          </LayoutArticleStyled>
          <div>
            <ListStyled>
              <li>No multiple classes. </li>
              <li>Multiple staff/educators.</li>
              <li>You can upgrade to organization later.</li>
            </ListStyled>
          </div>
          <LayoutButtonStyled>
            <ButtonStyled onClick={() => naviagte("/ChoosePlan")}>
              Create a single class
            </ButtonStyled>
          </LayoutButtonStyled>
        </LayoutClassStyled>

        <LayoutClassStyled>
          <LayoutImageStyled>
            <ImageStyled src="assets\organization.png" alt="icon" />
          </LayoutImageStyled>
          <LayoutHeadingStyled>
            <HeadingStyled>Organization</HeadingStyled>
          </LayoutHeadingStyled>
          <LayoutArticleStyled>
            <ArticleStyled>
              Designed for schools, universities, etc...
            </ArticleStyled>
          </LayoutArticleStyled>
          <div>
            <ListStyled>
              <li>Manage multiple classes within the organization.</li>
              <li>Multiple staff/educators.</li>
              <LiStyled>Can not downgrade to a single class.</LiStyled>
            </ListStyled>
          </div>
          <LayoutButtonStyled>
            <ButtonStyled>Create an organization</ButtonStyled>
          </LayoutButtonStyled>
        </LayoutClassStyled>
      </LayoutChoosingClassStyled>
    </LayoutPageStyled>
  );
}
export default ChooseTenant;
