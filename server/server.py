import os, shutil, tempfile
from pathlib import Path
import yt_dlp
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from starlette.background import BackgroundTask

KEY = os.environ["API_KEY"]
app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)

def run(url, download=False, **opts):
    if not url.startswith(("http://", "https://")):
        raise HTTPException(400, "bad url")
    try:
        with yt_dlp.YoutubeDL({"noplaylist": True, "quiet": True, **opts}) as y:
            return y.extract_info(url, download=download)
    except yt_dlp.utils.DownloadError as e:
        raise HTTPException(422, str(e))

@app.get(f"/{KEY}/info")
def info(url: str):
    i = run(url)
    return {"title": i.get("title"), "thumbnail": i.get("thumbnail")}

@app.get(f"/{KEY}/download")
def download(url: str, q: int = 720):
    tmp = tempfile.mkdtemp()
    try:
        run(url, True, outtmpl=f"{tmp}/video.%(ext)s", merge_output_format="mp4",
            format_sort=[f"res:{q}", "vcodec:h264", "acodec:aac"],
            format="bv*+ba/b")
        file = next(Path(tmp).glob("video.*"))
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return FileResponse(file, filename=file.name,
                        background=BackgroundTask(shutil.rmtree, tmp, ignore_errors=True))
