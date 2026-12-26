const fs = require("fs");
const path = require("path");

const UPLOAD_DIR = path.join(__dirname, "../../uploads");

function ensureUploadDir() {
  if (!fs.existsSync(UPLOAD_DIR)) {
    fs.mkdirSync(UPLOAD_DIR, { recursive: true });
  }
}

/**
 * Lightweight zero-dependency multipart/form-data parser.
 * Parses text fields into req.body and saves uploaded image file to /uploads (req.file).
 * Non-multipart requests (e.g. application/json) pass straight through.
 */
function parseMultipart(req, res, next) {
  const contentType = req.headers["content-type"] || "";
  if (!contentType.includes("multipart/form-data")) {
    return next();
  }

  const match = contentType.match(/boundary=(?:"([^"]+)"|([^;\s]+))/i);
  if (!match) {
    return res.status(400).json({ message: "Thiếu boundary trong multipart/form-data" });
  }

  const boundary = match[1] || match[2];
  const chunks = [];

  req.on("data", chunk => chunks.push(chunk));
  req.on("error", err => next(err));
  req.on("end", () => {
    try {
      const rawBuffer = Buffer.concat(chunks);
      const boundaryBuf = Buffer.from(`--${boundary}`);
      const fields = {};
      let uploadedFile = null;

      let pos = rawBuffer.indexOf(boundaryBuf);
      while (pos !== -1) {
        pos += boundaryBuf.length;

        // End of multipart body ("--")
        if (rawBuffer.slice(pos, pos + 2).toString() === "--") {
          break;
        }

        // Skip leading CRLF
        if (rawBuffer.slice(pos, pos + 2).toString() === "\r\n") {
          pos += 2;
        }

        const nextBoundaryPos = rawBuffer.indexOf(boundaryBuf, pos);
        if (nextBoundaryPos === -1) break;

        // Trim trailing CRLF before next boundary
        let partEnd = nextBoundaryPos;
        if (rawBuffer.slice(partEnd - 2, partEnd).toString() === "\r\n") {
          partEnd -= 2;
        }

        const part = rawBuffer.slice(pos, partEnd);
        const headerEnd = part.indexOf(Buffer.from("\r\n\r\n"));
        if (headerEnd !== -1) {
          const headerText = part.slice(0, headerEnd).toString("utf8");
          const bodyBuf = part.slice(headerEnd + 4);

          const nameMatch = headerText.match(/name="([^"]+)"/i);
          const filenameMatch = headerText.match(/filename="([^"]*)"/i);

          if (nameMatch) {
            const fieldName = nameMatch[1];
            if (filenameMatch && filenameMatch[1]) {
              ensureUploadDir();
              const originalName = path.basename(filenameMatch[1]);
              const ext = path.extname(originalName) || ".jpg";
              const safeName = `${Date.now()}-${Math.round(Math.random() * 1e6)}${ext}`;
              const destPath = path.join(UPLOAD_DIR, safeName);
              fs.writeFileSync(destPath, bodyBuf);

              uploadedFile = {
                fieldname: fieldName,
                originalname: originalName,
                filename: safeName,
                path: destPath,
                size: bodyBuf.length
              };
            } else {
              fields[fieldName] = bodyBuf.toString("utf8");
            }
          }
        }

        pos = nextBoundaryPos;
      }

      req.body = fields;
      req.file = uploadedFile;
      next();
    } catch (error) {
      next(error);
    }
  });
}

module.exports = { parseMultipart, UPLOAD_DIR };
