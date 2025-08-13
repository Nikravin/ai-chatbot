# Testing FastAPI Integration

## Quick Test of Your FastAPI Endpoint

To test if your FastAPI backend is working correctly with the Flutter app, you can test the endpoint manually:

### 1. Test with Browser/Postman
Open your browser or Postman and try:
```
http://127.0.0.1:8000/genrate?prompt=Hello
```

### 2. Test with curl (Command Line)
```bash
curl "http://127.0.0.1:8000/genrate?prompt=Hello%20how%20are%20you"
```

### 3. Expected Response Formats

Your FastAPI should return one of these formats:

**Option 1: JSON Object**
```json
{
  "response": "Hello! How can I help you today?"
}
```

**Option 2: Plain Text**
```
Hello! How can I help you today?
```

**Option 3: Other JSON structures (also supported)**
```json
{
  "message": "Hello! How can I help you today?"
}
```
or
```json
{
  "text": "Hello! How can I help you today?"
}
```

### 4. Flutter App Debug Logs

When you run the Flutter app, check the console for debug logs:
- `Making request to: http://127.0.0.1:8000/genrate?prompt=...`
- `Response body: ...`

### 5. Common Issues & Solutions

**Issue 1: Connection refused**
- Make sure your FastAPI server is running on http://127.0.0.1:8000
- Check if the endpoint `/genrate` exists

**Issue 2: CORS Error**
Add CORS middleware to your FastAPI:
```python
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

**Issue 3: Empty Response**
Make sure your FastAPI endpoint returns a response in one of the supported formats above.

### 6. Sample FastAPI Code

If you need a reference, here's a simple FastAPI endpoint:

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/genrate")
async def generate_response(prompt: str):
    # Your AI logic here
    response = f"You said: {prompt}. This is my response!"
    
    return {"response": response}
    # Or simply return: response
```

### 7. Running Your FastAPI Server

Make sure to run your server with:
```bash
uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

### 8. Updating the Flutter App Endpoint

If your endpoint is different, update the `api_config.dart` file:
```dart
class ApiConfig {
  static const String baseUrl = 'http://YOUR_IP:YOUR_PORT';
  static const String generateEndpoint = '/your_endpoint';
  // ...
}
```
