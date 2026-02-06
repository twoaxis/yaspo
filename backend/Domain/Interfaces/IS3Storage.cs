namespace Domain.Interfaces;

public interface IS3Storage
{
	public string GeneratePresignedUploadUrl(string key, string type, long size);
	public Task<bool> VerifyFileExists(string key);
}
