import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import AnnouncementService from '../../src/services/announcement.service.js';

describe('AnnouncementService', () => {
	let announcementService;
	let axiosStub;

	beforeEach(() => {
		announcementService = new AnnouncementService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('getAnnouncements', () => {
		it('should call GET /classes/single/announcements by default', async () => {
			const mockData = [{ id: 1, content: 'Test announcement' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await announcementService.getAnnouncements();

			expect(axiosStub.calledOnceWithExactly('/classes/single/announcements')).toBe(true);
			expect(result).toEqual(mockData);
		});

		it('should call GET /classes/:classId/announcements with specific classId', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: [] });

			await announcementService.getAnnouncements('class-123');

			expect(axiosStub.calledOnceWithExactly('/classes/class-123/announcements')).toBe(true);
		});
	});

	describe('createAnnouncement', () => {
		it('should call PUT /classes/single/announcements with content', async () => {
			const mockResponse = { id: 2, content: 'New announcement' };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves({ data: mockResponse });

			const result = await announcementService.createAnnouncement('New announcement');

			expect(axiosStub.calledOnceWithExactly('/classes/single/announcements', { content: 'New announcement' })).toBe(true);
			expect(result).toEqual(mockResponse);
		});
	});

	describe('deleteAnnouncement', () => {
		it('should call DELETE /classes/single/announcements/:id', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await announcementService.deleteAnnouncement(5);

			expect(axiosStub.calledOnceWithExactly('/classes/single/announcements/5')).toBe(true);
		});
	});
});
