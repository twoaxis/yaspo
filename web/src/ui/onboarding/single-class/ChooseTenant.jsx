import styled from "styled-components";

export const LayoutPageStyled = styled("div")`
`;
export const LayoutHeaderStyled = styled("div")`
	margin-top: 100px;
	margin-bottom: 20px;
	text-align: center;
`;
export const HeaderStyled = styled("h1")`
	font-family: "Sen", sans-serif;
	font-size: 30px;
	font-weight: 400;
	font-style: normal;
	margin-bottom: 50px;
`;
export const LayoutChoosingClassStyled = styled("div")`
	display: flex;
	width: 800px;
	margin: 0 auto;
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
	border: 1px solid rgba(196, 196, 196, 1);
	border-radius: 10px;
  	box-shadow: 0px 0 15px rgba(0, 0, 0, 0.25);
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: space-evenly;
	padding: 10px 20px;
	flex: 1;

	& + div {
		margin-left: 20px;
	}
`;
export const LiStyled = styled("li")`
	color: #a72222;
`;
export default function ChooseTenantType({ setTenantType }) {

	return (
		<LayoutPageStyled>
			<LayoutHeaderStyled>
				<HeaderStyled>How do you plan on using YASPO?</HeaderStyled>
			</LayoutHeaderStyled>
			<LayoutChoosingClassStyled>
				<LayoutClassStyled>
					<LayoutImageStyled>
						<ImageStyled src="/icons/singleclass.png" alt="icon" />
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
						<ButtonStyled onClick={() => setTenantType("SINGLE_CLASS")}>
							Create a single class
						</ButtonStyled>
					</LayoutButtonStyled>
				</LayoutClassStyled>

				<LayoutClassStyled>
					<LayoutImageStyled>
						<ImageStyled src="/icons/organization.png" alt="icon" />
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
						<ButtonStyled onClick={() => setTenantType("ORGANIZATION")}>Create an organization</ButtonStyled>
					</LayoutButtonStyled>
				</LayoutClassStyled>
			</LayoutChoosingClassStyled>
		</LayoutPageStyled>
	);
}
