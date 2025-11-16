Personal Finance Tracker CLI (Bash & Python/Gemini)

This project provides two command-line interface (CLI) tools for tracking personal finances: a lightweight Bash script and a feature-rich Python script that includes AI-powered financial analysis using the Gemini API.

🚀 Features

Transaction Logging: Easily add income and expense records with dates, categories, amounts, and descriptions.

Reporting (Bash): Generate monthly summaries, including total income, total expenses, and net balance.

Visualization (Bash): ASCII bar chart visualization of top expense categories.

AI Financial Analysis (Python): Generates a comprehensive financial report, including an executive summary, income/expense breakdown, and actionable recommendations using the Google Gemini API.

Persistence: Data is saved locally in simple text/JSON formats.

💾 Project Structure

File

Description

Language

Data Format

finance_tracker.sh

Core CLI tool with basic reporting and visualization.

Bash

finance_data.txt (pipe-separated)

finance_tracker.py

Advanced CLI tool with structured data handling and AI reporting.

Python

data.json (JSON)

README.md

This setup and usage guide.

Markdown

N/A

🛠️ Setup and Installation

Python Version (finance_tracker.py)

The Python version requires the requests library to communicate with the Gemini API for generating the financial reports.

Prerequisites: Ensure you have Python 3.8+ installed.

Install Dependencies:

pip install requests


API Key: The script is designed to run in environments where the API key is automatically provided (like the Google AI Canvas environment). If running locally, you would need to insert your Gemini API key into the API_KEY variable inside finance_tracker.py. For this provided version, leave API_KEY = "" as instructed.

Bash Version (finance_tracker.sh)

The Bash version is highly portable and requires no external dependencies, relying only on standard Linux utilities (awk, grep, sort, bc).

Permissions: Make the script executable:

chmod +x finance_tracker.sh


💻 Usage

1. Python Tracker (finance_tracker.py)

Run the script directly from your terminal:

python finance_tracker.py


Menu Options:

1. Add Transaction: Enter details which are saved to data.json.

2. View Last 10 Transactions: Shows recent entries.

3. Generate AI Financial Report: This function aggregates all data in data.json, sends it to the Gemini model for analysis, and prints the detailed report and recommendations.

2. Bash Tracker (finance_tracker.sh)

Run the executable script:

./finance_tracker.sh


Menu Options:

1. Add Transaction: Entries are saved to finance_data.txt.

2. Generate Monthly Summary Report: Calculates total income, expenses, and net balance for a given month (YYYY-MM).

3. Visualize Top Expenses: Creates a simple ASCII bar chart of your top 5 expense categories.

4. View Raw Data: Prints all data from finance_data.txt in a formatted table.

📝 Data Storage

Python (data.json): Stores structured transaction records in JSON format.

Bash (finance_data.txt): Stores transactions in a pipe-separated (|) format:
YYYY-MM-DD|TYPE|CATEGORY|AMOUNT|DESCRIPTION
