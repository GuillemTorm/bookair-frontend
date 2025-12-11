---
description: Run Flutter Web in Chrome with CORS disabled
---

To run the Flutter application in Chrome with web security disabled (bypassing CORS issues during development), use the following command:

```bash
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

This command launches a new instance of Chrome with the `--disable-web-security` flag, allowing your frontend to communicate with a local backend (e.g., `localhost` or `192.168.x.x`) without being blocked by CORS policies.
