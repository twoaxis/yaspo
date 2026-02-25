using Amazon.S3;
using Amazon.S3.Model;
using Domain.Interfaces;
using System.Threading.Tasks;

namespace Infrastructure;

public class S3Storage(IAmazonS3 s3Client, string bucketName) : IS3Storage
{
	private readonly IAmazonS3 _s3Client = s3Client;
	private readonly string _bucketName = bucketName;

	public string GeneratePresignedUploadUrl(string key, string type, long size)
	{
		var request = new GetPreSignedUrlRequest
		{
			BucketName = _bucketName,
			Key = key,
			Verb = HttpVerb.PUT,
			Expires = DateTime.UtcNow.AddMinutes(5),
			ContentType = type,
			Headers =
			{
				ContentLength = size
			}
		};
		return _s3Client.GetPreSignedURL(request);
	}

	public string GeneratePresignedDownloadUrl(string key)
	{
		var request = new GetPreSignedUrlRequest
		{
			BucketName = _bucketName,
			Key = key,
			Verb = HttpVerb.GET,
			Expires = DateTime.UtcNow.AddMinutes(5),
		};
		return _s3Client.GetPreSignedURL(request);
	}

	public async Task<bool> VerifyFileExists(string key)
	{
		try
		{
			await _s3Client.GetObjectMetadataAsync(_bucketName, key);

			return true;
		}
		catch (AmazonS3Exception ex) when (ex.StatusCode == System.Net.HttpStatusCode.NotFound)
		{
			return false;
		}
	}

}
