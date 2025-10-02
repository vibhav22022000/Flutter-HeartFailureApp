# ❤️ Heart Failure Analysis App

A **comprehensive Flutter application** designed for analyzing **heart failure patient data** through interactive visualizations and advanced analytics.  
The app equips **healthcare professionals, researchers, and educators** with tools to **understand patient outcomes, predict risk levels, and compare patient metrics** in an intuitive, modern interface.

---

## 📖 Overview

This app provides:
- Interactive dashboards for survival outcomes, risk analysis, and patient comparisons.
- Real-time statistics with responsive layouts for mobile, tablet, and desktop.
- Predictive analytics modules that identify risk factors and stratify patients.

Built with **Flutter & Dart**, powered by **fl_chart** for dynamic visualizations.

---

## ✨ Key Features

### 📊 Data Visualization
- **Interactive Charts**: Bar, line, scatter, and pie charts.
- **Real-time Stats**: Dynamic updates on patient outcomes.
- **Responsive Design**: Optimized for mobile (< 600px), tablet (600–900px), and desktop (> 900px).

### 🏥 Core Modules
1. **Statistics Dashboard**  
   - Survival outcome analysis  
   - Gender distribution  
   - Medical conditions breakdown  
   - Age group distribution  

2. **Risk Prediction Analysis**  
   - Automated risk score calculation (0–100 scale)  
   - Risk categories: Low → Very High  
   - Risk factor identification  
   - Alerts for high-risk patients  

3. **Patient Comparison**  
   - Side-by-side comparison of two patients  
   - Visual metric + condition comparison  
   - Risk score differential  

4. **Survival Timeline**  
   - Patient distribution across time  
   - Cumulative survival rate  
   - Follow-up analysis  
   - Survival vs. deceased visualization  

5. **Correlation Analysis**  
   - Age vs Ejection Fraction scatter plots  
   - Age vs Survival patterns  
   - EF vs Survival outcomes  
   - Serum Creatinine vs Survival  
   - Serum Sodium vs Survival  

---

## 📱 User Experience

- **Material Design 3** with a **modern teal theme**  
- Scrollable charts (all axis labels visible)  
- Touch tooltips for detailed insights  
- Graceful handling of empty/missing data  
- Responsive layouts with text overflow protection  

---

## ⚙️ Technical Specifications

### 📑 Data Model
Each patient record includes:  
- **Demographics**: Age, Gender  
- **Cardiac Metrics**: Ejection Fraction (%)  
- **Lab Values**: Serum Creatinine, Serum Sodium, CPK, Platelets  
- **Comorbidities**: Diabetes, Anaemia, High Blood Pressure, Smoking  
- **Outcomes**: Follow-up time (days), Death event (survival status)  

### 🏗 Architecture
- **Data Service**: CSV parsing & statistical calculations  
- **Risk Calculator**: Advanced scoring algorithm  
- **Responsive Layouts**: MediaQuery-based breakpoints  
- **State Management**: StatefulWidgets for dynamic updates  

### 📂 Dataset
- Heart failure clinical records dataset  
- 299 patients  
- 13 clinical features  

---

## 🔧 Use Cases
- Clinical research & analysis  
- Patient risk stratification  
- Medical education & training  
- Healthcare data visualization demos  
- Predictive analytics in cardiology  

---

## 💻 Platform Support
- ✅ Android  
- ✅ iOS  
- ✅ Web  
- ✅ Windows  
- ✅ macOS  
- ✅ Linux  

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable)  
- Dart SDK  
- Device/emulator for testing  

### Installation
```bash
# Clone the repository
git clone https://github.com/your-username/heart-failure-analysis-app.git

# Navigate into the project
cd heart-failure-analysis-app

# Install dependencies
flutter pub get

# Run the app
flutter run

```
## 📦 Dependencies

- fl_chart
 – interactive charting library

- csv
 – dataset parsing

- intl
 – formatting utilities

## 🛠 Future Enhancements

- ML integration for advanced survival prediction

- Patient record management (CRUD)

- Integration with FHIR/HL7 APIs for hospital systems

- Export analysis results to PDF/Excel

## 📜 License

- This project is licensed under the MIT License – see the LICENSE
 file for details.

## 🙌 Acknowledgements

- Heart Failure Clinical Records Dataset

- Flutter & Dart Community

- Material Design 3 Guidelines
