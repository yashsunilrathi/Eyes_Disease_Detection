# OcuNova - AI-Powered Eye Disease Detection

OcuNova is a comprehensive eye disease detection platform that combines AI-powered image analysis with symptom-based assessment to provide accurate diagnoses for common eye conditions.

## Features

- 🖼️ **Retinal Image Analysis**: Upload retinal fundus images for AI-powered disease detection
- 📋 **Symptom Questionnaire**: Comprehensive symptom assessment for accurate diagnosis
- 🔄 **Dual Prediction System**: Primary external API with automatic local fallback
- 🏥 **Medical Accuracy**: Trained on medical datasets for reliable results
- 👤 **User Authentication**: Secure user accounts with Supabase
- 📊 **Detection History**: Track and review previous analyses
- 🎨 **Modern UI**: Clean, responsive interface built with Next.js

## Architecture

### Frontend (Next.js)
- **Framework**: Next.js 15 with TypeScript
- **UI Components**: Radix UI with Tailwind CSS
- **Authentication**: Supabase Auth
- **Database**: Supabase PostgreSQL

### Backend Services
- **Flask API**: Python Flask server for retina validation (port 5000)
- **Local Predictor**: Python Flask service for image classification (port 8000)
- **External API**: Hugging Face Space for advanced predictions (fallback)

## Quick Start

### Prerequisites
- Node.js 18+
- Python 3.8+
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ocunova
   ```

2. **Install Node.js dependencies**
   ```bash
   npm install
   ```

3. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Environment Setup**
   - Copy `.env.example` to `.env.local`
   - Configure Supabase credentials
   - Set up Google Generative AI API key

5. **Start the services**

   **Terminal 1: Next.js Frontend**
   ```bash
   npm run dev
   ```

   **Terminal 2: Flask Backend (Retina Validation)**
   ```bash
   python backend/app.py
   ```

   **Terminal 3: Local Predictor (Optional Fallback)**
   ```bash
   python run_local_predictor.py
   ```

6. **Access the application**
   - Frontend: http://localhost:3000
   - Retina Validation API: http://localhost:5000
   - Local Predictor API: http://localhost:8000

## Prediction System

OcuNova uses a robust dual-prediction system:

### Primary: External Hugging Face API
- Advanced deep learning models
- High accuracy for complex cases
- Hosted on Hugging Face Spaces

### Fallback: Local Classifier
- Lightweight image analysis using PIL and NumPy
- Basic heuristics for common eye diseases
- No external dependencies required
- **No Hugging Face deployment needed**

## Deployment Options

### Option 1: Full External API (Recommended for Production)
- Use Hugging Face Space for predictions
- Highest accuracy
- Requires stable internet connection

### Option 2: Local Fallback Only (Offline Capable)
- Run `python run_local_predictor.py` to start local service
- Automatic fallback when external API fails
- Works completely offline
- **No Hugging Face deployment required**

### Option 3: Hybrid (Current Setup)
- Primary: External API
- Fallback: Local classifier
- Best of both worlds
- Graceful degradation

## API Endpoints

### Retina Validation
```
POST /api/validate-retina
```
Validates if uploaded image is a retinal fundus image.

### Disease Prediction
```
POST /api/predict
```
Analyzes retinal image for eye diseases.

### Local Predictor (Fallback)
```
POST /predict
```
Local image classification service.

## Supported Eye Conditions

- **Normal**: Healthy retinal image
- **Cataract**: Lens opacity affecting vision
- **Glaucoma**: Optic nerve damage
- **Diabetic Retinopathy**: Diabetes-related retinal damage

## Development

### Project Structure
```
├── app/                    # Next.js app directory
│   ├── api/               # API routes
│   ├── detect/            # Detection page
│   └── ...
├── backend/               # Flask backend
├── components/            # React components
├── lib/                   # Utility libraries
├── local_predictor.py     # Local prediction service
├── requirements.txt       # Python dependencies
└── ...
```

### Key Files
- `app/api/predict/route.ts` - Prediction API with fallback logic
- `app/detect/page.tsx` - Main detection interface
- `backend/app.py` - Retina validation service
- `local_predictor.py` - Local prediction fallback
- `new_model.py` - ML model for symptom-based predictions

## Troubleshooting

### Common Issues

1. **External API Unavailable**
   - The app automatically falls back to local prediction
   - Check console for "Using local prediction service" message

2. **Retina Validation Fails**
   - Ensure image is a clear retinal fundus photograph
   - Check image quality and lighting

3. **Python Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Port Conflicts**
   - Frontend: 3000
   - Backend: 5000
   - Local Predictor: 8000

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Disclaimer

This application is for educational and research purposes only. It should not be used as a substitute for professional medical diagnosis. Always consult with qualified healthcare professionals for medical advice.