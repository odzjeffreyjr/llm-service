const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 8080;

app.set('trust proxy', true);

// Security middleware
app.use(helmet());
app.use(cors({
  origin: (process.env.ALLOWED_ORIGINS ? process.env.ALLOWED_ORIGINS.split(',') : ['http://localhost:3000', 'https://odzjeffreyjr.github.io', 'https://jeffreyoduman.tech', 'https://www.jeffreyoduman.tech']),
  credentials: true
}));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again later.'
});
app.use('/api/', limiter);

// Body parsing middleware
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ 
    status: 'healthy', 
    timestamp: new Date().toISOString(),
    service: 'llm-service'
  });
});

// Main chat endpoint
app.post('/api/chat', async (req, res) => {
  try {
    const apiKey = req.headers['x-api-key'];
    if (apiKey !== process.env.API_KEY) {
      return res.status(403).json({ error: 'Forbidden: Invalid API Key' });
    }
    const { message, context, max_tokens } = req.body;
    
    if (!message || typeof message !== 'string') {
      return res.status(400).json({ 
        error: 'Message is required and must be a string' 
      });
    }

    const response = await generateLLMResponse(message, context, max_tokens);
    
    res.json({
      response: response,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Chat error:', error);
    res.status(500).json({ 
      error: 'Internal server error', 
      message: 'Failed to generate response' 
    });
  }
});

// Function to generate LLM response using llama-server
async function generateLLMResponse(prompt, context, maxTokens = 100) {

  const safeMaxTokens = Math.min(parseInt(maxTokens) || 100, 300);

  // Validate context: ensure it's an array of { role, content }
  const validContext = Array.isArray(context)
    ? context.filter(msg =>
        msg &&
        typeof msg.role === 'string' &&
        typeof msg.content === 'string'
      )
    : [];

  const systemPrompt = `
    You are Jeffrey Oduman's personal AI assistant. You should answer questions about Jeffrey based on the following information:

    Jeffrey Oduman is a Computer Science and Robotics student at the University of Pennsylvania (BSE in Computer Science and MSE in Robotics), concentrating in Artificial Intelligence, with an outstanding GPA of 3.91. He graduated from the African Leadership Academy, where he earned distinctions such as Best in South Africa for A-Level Mathematics (97%) and Computer Science (96%), and was awarded the Uganda National High School Chess Gold Medal. 

    Jeffrey has demonstrated leadership as Hack Club President, Science & Robotics President, Chess President, Student Government Academic Representative, and House Captain. He is skilled in Python, Kotlin, Java, C++, OCaml, SQL, JavaScript, and HTML/CSS, and experienced with tools like Git, Firebase, Docker, and Tableau. His machine learning experience includes using models like BERT, FinBERT, and Faster-Whisper.

    His notable projects include:
    - **Quantum Trading**: a trading terminal with autonomous execution and back-testing using Alpaca API.
    - **Transparency Now**: a Kotlin-based government accountability app qualified for the ALX Startup Incubator.
    - **NBA Predictor**: a logistic regression model (84.7% accuracy) to predict NBA game outcomes.
    - **JoyNet** (at SafeLab): a full-stack social media research platform using BERT and Faster-Whisper for video sentiment analysis and automated scraping from TikTok, Threads, and Instagram.

    Jeffrey currently contributes to:
    - **Penn Electric Racing**: implementing microcontroller logic, I2C debugging, and aero sensor integration.
    - **Sung Robotics Group**: extending Dubins Path theory into a 3D kinematic framework and solving inverse kinematics via gradient descent.
    - **Teaching Assistant**: for CIS 1200 (Programming Languages and Techniques) where he leads recitations, office hours, and grading.

    He is also the founder and lead writer of *Let’s Talk Afrika*, an Afro-centric political blog focused on increasing youth engagement in African politics, and has published work in political sociology connecting colonial history to modern socioeconomic outcomes.

    For a more complete portfolio, visit:
    - Personal Website: [jeffreyoduman.tech](https://www.jeffreyoduman.tech/)
    - GitHub: [github.com/odzjeffreyjr](https://github.com/odzjeffreyjr)
    - Blog: [letstalkafrika.com](https://letstalkafrika.com/)
    - LinkedIn: [linkedin.com/in/jeffrey-oduman-533094216](https://linkedin.com/in/jeffrey-oduman-533094216)

    If asked about something you don't know, respond: "I'm not sure about that. Please contact Jeffrey directly."
    Be helpful, professional, and knowledgeable based on the information above.
  `;


  const requestBody = {
    model: "/app/server/models/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf", // or whatever model your server supports
    messages: [
      { 
        role: "system", 
        content: systemPrompt },
      ...validContext,
      { 
        role: "user", 
        content: prompt }
    ],
    max_tokens: safeMaxTokens
  };

  try {
    const LLAMA_URL = process.env.LLAMA_URL || 'http://localhost:8081/v1/chat/completions';
    console.log("Sending prompt to LLM:", prompt);
    const response = await axios.post(LLAMA_URL, requestBody, 
      {
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer no-key"
        },
          timeout: 30000
      }
    );
    console.log("LLM response received:", response.data);

    return (
      response &&
      response.data &&
      response.data.choices &&
      response.data.choices[0] &&
      response.data.choices[0].message &&
      response.data.choices[0].message.content
    ) || "[No response]";

  } catch (error) {
    throw new Error(`Failed to fetch from llama-server: ${error.message}`);
  }
}

// Error handling middleware
app.use((error, req, res, next) => {
  console.error('Unhandled error:', error);
  res.status(500).json({ 
    error: 'Internal server error',
    message: process.env.NODE_ENV === 'development' ? error.message : 'Something went wrong'
  });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ 
    error: 'Not found',
    message: 'The requested endpoint does not exist'
  });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`LLM Service running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/health`);
  console.log(`Chat API: http://localhost:${PORT}/api/chat`);
});

module.exports = app;
