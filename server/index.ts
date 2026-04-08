import express from "express";

const app = express();
app.use(express.json());

const NC_BASE = process.env.NC_BASE_URL || "http://localhost:8080";

app.post("/api/auth/login", async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    res.status(400).json({ ok: false, error: "email and password are required" });
    return;
  }

  // Extract userid from email: "piyush@cloudspace.home" → "piyush"
  const userid = email.split("@")[0];

  try {
    // Authenticate against Nextcloud OCS API using userid (not email)
    const ocsUrl = `${NC_BASE}/ocs/v1.php/cloud/users/${encodeURIComponent(userid)}`;
    const response = await fetch(ocsUrl, {
      headers: {
        "OCS-APIREQUEST": "true",
        Authorization: "Basic " + Buffer.from(`${userid}:${password}`).toString("base64"),
      },
    });

    const xml = await response.text();

    if (!response.ok || xml.includes("<statuscode>997</statuscode>")) {
      res.status(401).json({ ok: false, error: "Invalid credentials" });
      return;
    }

    // Parse user details from OCS XML response
    const extract = (tag: string): string => {
      const match = xml.match(new RegExp(`<${tag}>([^<]*)</${tag}>`));
      return match ? match[1] : "";
    };

    res.json({
      ok: true,
      user: {
        id: userid,
        name: extract("displayname"),
        email: extract("email"),
        quota: extract("quota"),
      },
    });
  } catch (err) {
    res.status(502).json({ ok: false, error: "Could not reach Nextcloud" });
  }
});

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`Server listening on port ${PORT}`);
});
