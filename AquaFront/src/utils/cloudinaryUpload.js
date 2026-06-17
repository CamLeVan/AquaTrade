import api from '../services/api';

const VIDEO_FOLDER = 'aquatrade/videos';

export const uploadVideoToCloudinary = async (file) => {
  const signatureResponse = await api.get('/media/upload-signature');
  const signatureData = signatureResponse.data?.data;

  if (!signatureData?.signature || !signatureData?.timestamp) {
    throw new Error('Backend did not return a valid Cloudinary signature.');
  }

  const formData = new FormData();
  formData.append('file', file);
  formData.append('api_key', signatureData.apiKey);
  formData.append('timestamp', signatureData.timestamp);
  formData.append('signature', signatureData.signature);
  formData.append('upload_preset', signatureData.uploadPreset);
  formData.append('folder', VIDEO_FOLDER);

  const uploadUrl = `https://api.cloudinary.com/v1_1/${signatureData.cloudName}/video/upload`;
  const uploadResponse = await fetch(uploadUrl, {
    method: 'POST',
    body: formData
  });

  const uploadData = await uploadResponse.json();
  if (!uploadResponse.ok) {
    throw new Error(uploadData?.error?.message || 'Cloudinary video upload failed.');
  }

  return {
    videoUrl: uploadData.secure_url,
    videoPublicId: uploadData.public_id,
    bytes: uploadData.bytes,
    duration: uploadData.duration,
    originalFilename: uploadData.original_filename
  };
};
