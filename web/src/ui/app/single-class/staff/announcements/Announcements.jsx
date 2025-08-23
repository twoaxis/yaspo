import React, { useState } from 'react';
import styled from 'styled-components';
import { Btn } from '../common/button/Button';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import { faCircleUser, faEllipsisVertical } from '@fortawesome/free-solid-svg-icons';



export const TypingSection = styled("div")`
  width: 100%;
  height: 260px;
  `; 
export const TypingArea = styled("div")`
  width: 500px;
  height: 260px;
  margin: auto;
  border-bottom: solid var(--border-color) 1px;
  align-content: center;
  position: relative;
  `;
export const TextArea = styled("textarea")`
  width: 500px;
  height: 140px;
  background: var(--gray-two);
  font-size: 15px;
  border: none;
  border-radius: 15px;
  padding: 18px 24px;
  resize: none;
  caret-color: var(--primary-color);
  &::placeholder{
    color: #0000005b;
    font-size: 15px;
  }
  &:focus{
    outline-color: var(--primary-color);
  }
  `;
export const Button = styled(Btn)`
  position: absolute;
  top: 205px;
  right: 0;
`;
export const PostsSection = styled("div")`
  width: 100%;
  height: calc(100% - 250px);
`;
export const PostsList = styled("div")`
  width: 500px;
  height: 250px;
  margin: auto;
`;
export const Posts = styled("div")`
  width: 100%;
  min-height: 100px;
  border: 1px solid var(--border-color);
  border-radius: 15px;
  padding: 15px 15px 15px 24px;
  margin: 25px 0;
`;
export const ProfileSec = styled("div")`
  width: 100%;
  height: 40px;
  display: flex;  
  justify-content: space-between;
`;
export const ProfileDetails = styled("div")`
  width: 100%;
  height: auto;
  display: flex;
  `;
export const ProfileAvatar = styled(FontAwesomeIcon)`
  width: 30px;
  height: auto;
  margin: 0 0 12px 0;
  align-items: center;
  `;
export const ProfileName = styled("p")`
  font-size: 12px;
  margin: 7px 10px;
  `;
export const Ellipsis = styled(FontAwesomeIcon)`
  margin: 7px 0 7px 10px;
  `;
export const Para = styled("p")`
  width: 100%;
  height: auto;
`
export default function Announcements() {
  const [para, setPara] = useState([
    "This is the newest announcement. New.",
    "Tomorrow we have a meeting at 10 PM eastern european time."
  ]);
  const [newPara, setNewPara] = useState("")
  function Post() {
    setPara(para => [...para, newPara]);
    setNewPara("")
  }
  function ChangeInput(param) {
    setNewPara(param.target.value)
  }
  return (
    <>
      <TypingSection>
        <TypingArea>
          <TextArea placeholder="Write an announcement to the students..." value={newPara} onChange={ChangeInput}/>
          <Button onClick={() => Post()}>Post</Button>
        </TypingArea>
      </TypingSection>
      <PostsSection>
        <PostsList>
        {para.map((para) =>
            <Posts>
              <ProfileSec>
                <ProfileDetails>
                  <ProfileAvatar icon={faCircleUser} />
                  <ProfileName>Mr. Mahmoud Morad</ProfileName>
                </ProfileDetails>
                <Ellipsis icon={faEllipsisVertical} />
              </ProfileSec>
              <Para>
                  {para}
              </Para>
            </Posts>
          )}
        </PostsList>
      </PostsSection>
    </>
  )
}
