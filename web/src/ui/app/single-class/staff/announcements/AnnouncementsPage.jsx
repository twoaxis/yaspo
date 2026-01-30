import { useEffect, useState } from "react";
import styled from "styled-components";
import Announcement from "./Announcement";
import AnnouncementCreateForm from "./AnnouncementCreateForm";
import AnnouncementService from "../../../../../services/announcement.service";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faSpinner, faPlus } from "@fortawesome/free-solid-svg-icons";
import ErrorNotice from "../../../../common/notice/Error";
import Modal from "../../../../common/prompts/Modal";

const Page = styled("section")`
  width: 100%;
  min-height: 100vh;
  padding: 40px 0;
`;

const Container = styled("div")`
  width: min(760px, 92%);
  margin: 0 auto;
`;

const Header = styled("div")`
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 18px;
`;

const Title = styled("h1")`
  font-size: 34px;
  font-weight: 800;
  letter-spacing: -0.5px;
  margin: 0;
`;

const AddButton = styled("button")`
  width: 34px;
  height: 34px;
  border-radius: 9px;
  border: 1px solid var(--color-border);
  background: var(--color-primary);
  color: white;
  display: grid;
  place-items: center;
  cursor: pointer;
  transition: 0.2s;

  &:hover {
    transform: translateY(-1px);
    filter: brightness(0.95);
  }
`;

const Divider = styled("div")`
  height: 1px;
  width: 100%;
  background: var(--color-border);
  margin: 14px 0 20px;
`;

const LoadingSpinner = styled(FontAwesomeIcon)`
  text-align: center;
  margin: 0 auto;
  display: block;
  margin-top: 30px;
  font-size: 55px;
`;

const PostsSection = styled("div")`
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 14px;
`;

const InvisibleTrigger = styled("div")`
  position: fixed;
  inset: 0;
  z-index: 3;
`;

export default function AnnouncementsPage() {
  const announcementService = new AnnouncementService();

  const [pending, setPending] = useState(true);
  const [announcements, setAnnouncements] = useState([]);
  const [error, setError] = useState(false);
  const [openedOptions, setOpenedOptions] = useState(null);

  const [openCreateModal, setOpenCreateModal] = useState(false);

  useEffect(() => {
    (async () => {
      try {
        setAnnouncements(await announcementService.getAnnouncements());
      } catch {
        setError(true);
      } finally {
        setPending(false);
      }
    })();
  }, []);

  const addAnnouncement = (announcement) => {
    setAnnouncements([announcement, ...announcements]);
  };

  const removeAnnouncement = (idx) => {
    setOpenedOptions(null);
    setAnnouncements(announcements.filter((_, i) => idx != i));
  };

  const toggleOpenedOptions = (idx) => {
    if (openedOptions === idx) setOpenedOptions(null);
    else setOpenedOptions(idx);
  };

  return (
    <Page>
      <Container>
        <Header>
          <Title>Announcements</Title>

          <AddButton type="button" onClick={() => setOpenCreateModal(true)}>
            <FontAwesomeIcon icon={faPlus} />
          </AddButton>
        </Header>

        <Divider />

        <PostsSection>
          {pending && <LoadingSpinner icon={faSpinner} spin={true} />}
          {error && <ErrorNotice>Error loading announcements.</ErrorNotice>}

          {openedOptions != null && (
            <InvisibleTrigger onClick={() => setOpenedOptions(null)} />
          )}

          {announcements.map((announcement, idx) => (
            <Announcement
              key={announcement.id ?? idx}
              announcement={announcement}
              showOptions={openedOptions === idx}
              setShowOptions={() => toggleOpenedOptions(idx)}
              removeAnnouncement={() => removeAnnouncement(idx)}
            />
          ))}
        </PostsSection>
      </Container>

      {openCreateModal && (
        <Modal onDismiss={() => setOpenCreateModal(false)} width={400}>
          <AnnouncementCreateForm
            addAnnouncement={(a) => {
              addAnnouncement(a);
              setOpenCreateModal(false); 
            }}
          />
        </Modal>
      )}
    </Page>
  );
}
