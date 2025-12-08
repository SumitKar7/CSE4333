import subprocess

def convert_to_audio(video_path, output_path):
    cmd = ["ffmpeg", "-i", video_path, output_path]
    subprocess.run(cmd, check=True)
