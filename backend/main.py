import ollama
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional

app = FastAPI(title="AI Chatbot API", version="1.0.0")

# Add CORS middleware to allow requests from Flutter frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify exact origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Pydantic model for POST request body
class ChatRequest(BaseModel):
    prompt: str
    model: Optional[str] = "mistral"

# Support both GET and POST methods for flexibility
@app.get("/generate")
async def generate_get(prompt: str):
    """Handle GET requests with prompt as query parameter"""
    try:
        response = ollama.chat(
            model="mistral",
            # model="deepseek-r1:1.5b",
            messages=[{"role": "user", "content": prompt}]
        )
        return {"response": response["message"]["content"]}
    except Exception as e:
        return {"response": f"Error: {str(e)}"}

# Email writing endpoint
SYSTEM_PROMPT = """
You are a professional email copywriter who writes clear, concise, and engaging emails.
You adapt tone and style based on the purpose and audience.
"""

USER_PROMPT_TEMPLATE = """
Subject: {subject}

Write a professional email based on the above subject.
The email should:
1. Have a greeting
2. Provide context
3. Convey the main message clearly
4. End with a polite closing
"""

@app.get("/email")
async def bot_email_writer(subject: str):
    user_prompt = USER_PROMPT_TEMPLATE.format(subject=subject)
    
    try:
        response = ollama.chat(
            model="mistral",
            # model="deepseek-r1:1.5b",
            messages=[{"role": "user", "content": user_prompt}, {"role": "system", "content": SYSTEM_PROMPT}]
        )
        return {"response": response["message"]["content"]}
    except Exception as e:
        return {"response": f"Error: {str(e)}"}

