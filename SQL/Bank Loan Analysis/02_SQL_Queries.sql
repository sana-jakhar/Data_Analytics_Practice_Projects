CREATE DATABASE Bank_Loan_Analytics_Project;
USE Bank_Loan_Analytics_Project;

-- Data Exploration

SELECT *
FROM loan_details;

SELECT *
FROM loan_performance;

SELECT COUNT(*) AS total_records
FROM loan_details;

SELECT COUNT(*) AS total_records
FROM loan_performance;


-- 1. Year-wise Loan Amount

SELECT 
    YEAR(issue_d) AS year_of_issue,
    SUM(loan_amnt) AS total_loan_amount
FROM loan_details
GROUP BY YEAR(issue_d)
ORDER BY year_of_issue;


-- 2. Grade & Sub-grade-wise Revolving Balance

SELECT 
    ld.grade,
    ld.sub_grade,
    SUM(lp.revol_bal) AS total_revolving_balance
FROM loan_details AS ld
INNER JOIN loan_performance AS lp
    ON ld.id = lp.id
GROUP BY ld.grade, ld.sub_grade
ORDER BY ld.grade, ld.sub_grade;


-- 3. Total Payment: Verified vs Non-Verified

SELECT 
    ld.verification_status,
    CONCAT(
        '$',
        FORMAT(ROUND(SUM(lp.total_pymnt) / 1000000, 2), 2),
        'M'
    ) AS total_payment
FROM loan_details AS ld
INNER JOIN loan_performance AS lp
    ON ld.id = lp.id
GROUP BY ld.verification_status;


-- 4. State-wise Loan Status

SELECT 
    ld.addr_state,
    lp.last_credit_pull_d,
    ld.loan_status,
    COUNT(*) AS total_loans
FROM loan_details AS ld
INNER JOIN loan_performance AS lp
    ON ld.id = lp.id
GROUP BY 
    ld.addr_state,
    lp.last_credit_pull_d,
    ld.loan_status
ORDER BY lp.last_credit_pull_d;


-- 5. Home Ownership vs Last Payment Date

SELECT 
    ld.home_ownership,
    lp.last_pymnt_d,
    CONCAT(
        '$',
        FORMAT(ROUND(SUM(lp.last_pymnt_amnt) / 1000, 2), 2),
        'K'
    ) AS total_payment_amount
FROM loan_details AS ld
INNER JOIN loan_performance AS lp
    ON ld.id = lp.id
GROUP BY 
    ld.home_ownership,
    lp.last_pymnt_d
ORDER BY 
    lp.last_pymnt_d DESC,
    ld.home_ownership DESC;


-- 6. Loan Status Analysis

SELECT 
    loan_status,
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_loan_amount
FROM loan_details
GROUP BY loan_status
ORDER BY total_loans DESC;


-- 7. Loan Purpose Analysis

SELECT 
    purpose,
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_loan_amount,
    ROUND(AVG(loan_amnt), 2) AS average_loan_amount
FROM loan_details
GROUP BY purpose
ORDER BY total_loan_amount DESC;


-- 8. Average Interest Rate by Loan Grade

SELECT 
    grade,
    COUNT(*) AS total_loans,
    ROUND(AVG(int_rate), 2) AS average_interest_rate
FROM loan_details
GROUP BY grade
ORDER BY grade;


-- 9. Loan Analysis by Employment Length

SELECT 
    emp_length,
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_loan_amount,
    ROUND(AVG(loan_amnt), 2) AS average_loan_amount
FROM loan_details
GROUP BY emp_length
ORDER BY total_loan_amount DESC;


-- 10. Loan Analysis by Home Ownership

SELECT 
    home_ownership,
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_loan_amount,
    ROUND(AVG(loan_amnt), 2) AS average_loan_amount
FROM loan_details
GROUP BY home_ownership
ORDER BY total_loan_amount DESC;


-- 11. Interest Rate by Loan Grade

SELECT 
    grade,
    ROUND(MIN(int_rate), 2) AS minimum_interest_rate,
    ROUND(MAX(int_rate), 2) AS maximum_interest_rate,
    ROUND(AVG(int_rate), 2) AS average_interest_rate
FROM loan_details
GROUP BY grade
ORDER BY grade;


-- 12. Total Principal, Interest, Late Fees & Recoveries

SELECT
    ROUND(SUM(total_rec_prncp), 2) AS total_principal_received,
    ROUND(SUM(total_rec_int), 2) AS total_interest_received,
    ROUND(SUM(total_rec_late_fee), 2) AS total_late_fees,
    ROUND(SUM(recoveries), 2) AS total_recoveries
FROM loan_performance;


-- 13. Loan Performance by Grade

SELECT 
    ld.grade,
    COUNT(*) AS total_loans,
    SUM(ld.loan_amnt) AS total_loan_amount,
    ROUND(AVG(ld.int_rate), 2) AS average_interest_rate,
    ROUND(AVG(lp.total_pymnt), 2) AS average_total_payment
FROM loan_details AS ld
INNER JOIN loan_performance AS lp
    ON ld.id = lp.id
GROUP BY ld.grade
ORDER BY ld.grade;


-- 14. Top 10 States by Total Loan Amount

SELECT 
    addr_state,
    COUNT(*) AS total_loans,
    SUM(loan_amnt) AS total_loan_amount
FROM loan_details
GROUP BY addr_state
ORDER BY total_loan_amount DESC
LIMIT 10;
