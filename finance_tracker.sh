#!/bin/bash
# CLI Personal Finance Tracker - A local, text-file based management tool.
# Uses standard Linux commands: echo, cat, grep, awk, sort, printf.
# Data Format: YYYY-MM-DD|TYPE|CATEGORY|AMOUNT|DESCRIPTION

# Define the database file
DATA_FILE="finance_data.txt"

# ANSI Colors for better CLI experience
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# Function to initialize the database file
init_db() {
    # Check if the data file exists, and create it if it does not.
    if [ ! -f "$DATA_FILE" ]; then
        touch "$DATA_FILE"
        echo -e "${GREEN}Database file created: $DATA_FILE${NC}"
    fi
}

# Function to display the main menu
show_menu() {
    clear
    echo -e "${BLUE}==============================================${NC}"
    echo -e "${YELLOW}  CLI Personal Finance Tracker (2025)${NC}"
    echo -e "${BLUE}==============================================${NC}"
    echo -e "1) Add Transaction (Income/Expense)"
    echo -e "2) Generate Monthly Summary Report"
    echo -e "3) Visualize Top Expenses (Bar Chart)"
    echo -e "4) View Raw Data"
    echo -e "5) Exit"
    echo -e "${BLUE}----------------------------------------------${NC}"
    echo -n "Enter choice: "
}

# Function to add an income or expense transaction
add_transaction() {
    clear
    echo -e "${YELLOW}--- Add New Transaction ---${NC}"

    # Prompt user for data
    read -p "Date (YYYY-MM-DD, e.g., $(date +%Y-%m-%d)): " DATE
    if ! [[ $DATE =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        echo -e "${RED}Invalid date format. Aborting.${NC}"; sleep 2; return
    fi

    read -p "Type (i=Income, e=Expense): " TYPE_INPUT
    TYPE=""
    if [[ "$TYPE_INPUT" == "i" || "$TYPE_INPUT" == "I" ]]; then
        TYPE="Income"
    elif [[ "$TYPE_INPUT" == "e" || "$TYPE_INPUT" == "E" ]]; then
        TYPE="Expense"
    else
        echo -e "${RED}Invalid type. Aborting.${NC}"; sleep 2; return
    fi

    read -p "Category (e.g., Groceries, Rent, Salary): " CATEGORY
    
    read -p "Amount (e.g., 120.50): " AMOUNT
    if ! [[ $AMOUNT =~ ^[0-9]+([.][0-9]{1,2})?$ ]]; then
        echo -e "${RED}Invalid amount format. Aborting.${NC}"; sleep 2; return
    fi
    
    read -p "Description (optional): " DESCRIPTION
    
    # Append the transaction to the data file
    # Format: YYYY-MM-DD|TYPE|CATEGORY|AMOUNT|DESCRIPTION
    echo "$DATE|$TYPE|$CATEGORY|$AMOUNT|$DESCRIPTION" >> "$DATA_FILE"
    
    echo -e "${GREEN}Transaction added successfully!${NC}"
    sleep 2
}

# Function to generate the monthly summary report using grep and awk
monthly_report() {
    clear
    echo -e "${YELLOW}--- Monthly Summary Report ---${NC}"
    read -p "Enter Month and Year (YYYY-MM, e.g., $(date +%Y-%m)): " MONTH_YEAR
    
    if ! [[ $MONTH_YEAR =~ ^[0-9]{4}-[0-9]{2}$ ]]; then
        echo -e "${RED}Invalid month/year format. Aborting.${NC}"; sleep 2; return
    fi

    # 1. Use grep to filter transactions for the specific month/year
    local filtered_data=$(grep "^$MONTH_YEAR" "$DATA_FILE")

    if [ -z "$filtered_data" ]; then
        echo -e "${RED}No transactions found for $MONTH_YEAR.${NC}"; sleep 2; return
    fi

    # 2. Use AWK to perform calculations and print the detailed report
    local totals=$(echo "$filtered_data" | awk -F'|' '
        BEGIN { 
            income = 0.0; 
            expense = 0.0;
            printf "\nCategory Summary for %s:\n", ARGV[1]
            printf "-----------------------------------\n"
        }
        
        {
            # Aggregate totals and category summaries
            if ($2 == "Income") {
                income += $4;
                incomes[$3] += $4;
            } else if ($2 == "Expense") {
                expense += $4;
                expenses[$3] += $4;
            }
        }
        
        END {
            # Print detailed income
            for (cat in incomes) {
                printf "  %sIncome - %-10s: %s%.2f%s\n", "\033[0;32m", cat, "\033[0;32m", incomes[cat], "\033[0m"
            }
            # Print detailed expenses
            for (cat in expenses) {
                printf "  %sExpense - %-10s: %s%.2f%s\n", "\033[0;31m", cat, "\033[0;31m", expenses[cat], "\033[0m"
            }
            
            # Print grand totals separated by a custom marker for Bash parsing
            printf "---REPORT-SPLIT---\n"
            printf "%.2f|%.2f|%.2f\n", income, expense, income - expense
        }
    ' "$MONTH_YEAR")

    # Parse AWK output
    local summary=$(echo "$totals" | head -n -1 | sed '/---REPORT-SPLIT---/d')
    local grand_totals=$(echo "$totals" | tail -n 1)
    local income_total=$(echo "$grand_totals" | awk -F'|' '{print $1}')
    local expense_total=$(echo "$grand_totals" | awk -F'|' '{print $2}')
    local net_balance=$(echo "$grand_totals" | awk -F'|' '{print $3}')

    echo -e "$summary"
    echo -e "${BLUE}-----------------------------------${NC}"
    printf "Total Income:   ${GREEN}%.2f${NC}\n" "$income_total"
    printf "Total Expenses: ${RED}%.2f${NC}\n" "$expense_total"
    
    # Check if balance is positive or negative for color formatting
    if (( $(echo "$net_balance > 0" | bc -l) )); then
        printf "Net Balance:    ${GREEN}%.2f${NC}\n" "$net_balance"
    else
        printf "Net Balance:    ${RED}%.2f${NC}\n" "$net_balance"
    fi
    echo -e "${BLUE}-----------------------------------${NC}"
    
    read -p "Press Enter to continue..."
}

# Function to visualize top expense categories as a bar chart
visualize_expenses() {
    clear
    echo -e "${YELLOW}--- Expense Visualization (Top 5) ---${NC}"
    
    if [ ! -s "$DATA_FILE" ]; then
        echo -e "${RED}Database is empty. Add some transactions first.${NC}"; sleep 2; return
    fi
    
    # 1. Filter only 'Expense' transactions (grep).
    # 2. Sum amounts per category (AWK).
    # 3. Sort by amount and take the top 5 (sort, head).
    
    local expense_data=$(grep '|Expense|' "$DATA_FILE")
    
    if [ -z "$expense_data" ]; then
        echo -e "${RED}No expense transactions found.${NC}"; sleep 2; return
    fi

    # AWK calculates category totals, the grand total, and the maximum category value (for scaling)
    local report=$(echo "$expense_data" | awk -F'|' '
        {
            expenses[$3] += $4;
            total += $4;
        }
        
        END {
            # Find the max value for scaling the bars (crucial for relative bar lengths)
            max_val = 0
            for (cat in expenses) {
                if (expenses[cat] > max_val) {
                    max_val = expenses[cat]
                }
            }

            # Print category|amount|percentage|max_value
            for (cat in expenses) {
                percentage = (expenses[cat] / total) * 100
                printf "%s|%.2f|%.2f|%.2f\n", cat, expenses[cat], percentage, max_val
            }
        }
    ' | sort -t'|' -k2,2gr | head -n 5) # Sort by amount (field 2), descending (r), numeric (g)

    echo -e "\n${BLUE}Expense Category Breakdown:${NC}"
    echo -e "------------------------------------------------"
    
    # Process the sorted data and print the bar chart using printf
    echo "$report" | while IFS='|' read -r CATEGORY AMOUNT PERCENTAGE MAX_VAL; do
        
        # Calculate bar length (max width 50 chars) using 'bc' for floating point math
        BAR_LENGTH=$(echo "scale=0; ($AMOUNT / $MAX_VAL) * 50" | bc)
        
        # Use printf to build the bar string with ASCII blocks
        BAR=""
        for i in $(seq 1 $BAR_LENGTH); do
            BAR="${BAR}█"
        done

        # Print the formatted line: Category | Bar Chart + Value + Percentage
        printf "${RED}%-15s${NC} | ${BAR}%-50s ${RED}%.2f (${RED}%.0f%%)${NC}\n" "$CATEGORY" "" "$AMOUNT" "$PERCENTAGE"
        
    done
    
    echo -e "------------------------------------------------"
    read -p "Press Enter to continue..."
}

# Function to view raw data (using cat and awk for formatting)
view_raw_data() {
    clear
    echo -e "${YELLOW}--- Raw Transaction Data ---${NC}"
    
    if [ ! -s "$DATA_FILE" ]; then
        echo -e "${RED}Database is empty.${NC}"
    else
        echo -e "${BLUE}Date        | Type    | Category      | Amount      | Description${NC}"
        echo "--------------------------------------------------------------------------------"
        
        # Use awk for clean, consistent formatting of the raw data
        awk -F'|' '{ 
            # Field 1=Date, 2=Type, 3=Category, 4=Amount, 5=Description
            printf "%-11s | %-7s | %-13s | %-11.2f | %s\n", $1, $2, $3, $4, $5 
        }' "$DATA_FILE"
    fi
    
    read -p "Press Enter to continue..."
}


# Main application loop
main() {
    init_db
    
    while true; do
        show_menu
        read -r CHOICE
        
        case "$CHOICE" in
            1) add_transaction ;;
            2) monthly_report ;;
            3) visualize_expenses ;;
            4) view_raw_data ;;
            5)
                echo -e "${GREEN}Exiting Financial Tracker. Goodbye!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid choice. Please select 1-5.${NC}"
                sleep 2
                ;;
        esac
    done
}

# Execute the main function
main
