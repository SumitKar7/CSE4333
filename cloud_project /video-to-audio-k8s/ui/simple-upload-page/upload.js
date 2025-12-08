async function uploadVideo() {
    const fileInput = document.getElementById("fileInput");
    if (!fileInput.files.length) {
        alert("Please choose a video file first.");
        return;
    }

    const file = fileInput.files[0];
    const formData = new FormData();
    formData.append("file", file);

    try {
        const response = await fetch("http://YOUR_EC2_PUBLIC_IP:8000/upload", {
            method: "POST",
            body: formData,
        });

        const data = await response.json();
        console.log(data);

        if (data.video_id) {
            alert("Upload successful! Video ID: " + data.video_id);
        } else {
            alert("Upload failed.");
        }
    } catch (err) {
        console.error(err);
        alert("Error uploading file.");
    }
}
