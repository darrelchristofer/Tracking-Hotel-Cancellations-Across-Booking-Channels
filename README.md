# Tracking Hotel Cancellations Across Booking Channels

An end-to-end business intelligence portfolio project analyzing 119,390 bookings from two hotels in Portugal to find which booking channels lose the most stays to cancellations (July 2015 – August 2017).

**Tools Used:** Python (pandas), SQL (Google BigQuery), Power BI, Claude

**Methods / Metrics:** Data Cleaning, Data Validation, Data Modeling (Star Schema), Data Mart, Descriptive Analysis, AI-Assisted Dashboard Development, Cancellation Rate, Lead Time, Average Daily Rate (ADR), Estimated Lost Room Value

---

## 📌 Business Overview

Two hotels in Portugal, one in the city and one resort, recorded 119,390 bookings, but 37% of them ended without a stay. Almost half of all bookings came from online travel agencies (OTAs). We compare the booking channels to answer three questions:

1. Which booking channels lose the most bookings to cancellations?
2. Which OTA bookings are cancelled most often?
3. How much room value is lost, and when?

The goal is to help the accommodation team of an OTA decide which bookings to act on first.

---

## 🗂️ Dataset

Access through:
[Hotel Booking Demand](https://www.kaggle.com/jessemostipak/hotel-booking-demand) (Kaggle)

---

## 🧹 Before and After Cleaning
 
The raw data has one row for every booking, but no booking ID. This matters because 31,994 rows (27%) are exact copies of another row. We cannot tell if a copy is an error or another room in the same group booking, so we:
 
- keep the repeated rows and mark them in `is_repeated_row`
- leave them out of the main results
- compare both versions, to see if the answer changes
 
We only drop 829 rows: bookings without guests (180), without nights (645), without a clear channel (2), and with an impossible price (2).
 
| | Raw data | Clean data |
|---|---|---|
| **Rows** | 119,390 | 118,561 |
| **Columns** | 32 | 36 |
| **Repeated rows** | 31,994, not marked | Marked in `is_repeated_row` |
| **Bookings in the main results** | – | 86,635 |
| **Arrival date** | Split into 3 columns | 1 date column |
| **Period** | July 2015 – August 2017 | July 2015 – August 2017 |
| **One row is** | One booking | One booking |
 
---
 
## 🖼️ Dashboard Preview
 
Final Dashboard:
 
<img width="3200" height="1800" alt="image" src="https://github.com/user-attachments/assets/5a462e0e-c88e-468f-93a7-bafd07a769b7" />

 
### How the dashboard was made
 
1. **Prepare the data.** Export `mart_channel_monthly` from BigQuery as a CSV file.
2. **Choose the design.** Pick the questions, the main visual (two hotels), and three colors: gold `#CBA328`, brown `#5C5346` and ivory `#FFFFF0` (this can be changed based on the prompter)
3. **Build with AI.** Give the prompt below to Claude, which writes the report as a Power BI project (`.pbip`), including the DAX measures.
4. **Load the data.** Open the project in Power BI Desktop and click **Refresh**.
5. **Check the numbers.** Compare the dashboard with the SQL results, then save it as a `.pbix` file.
 
<details>
<summary><b>Prompt used to build the dashboard</b> (cleaned up into one prompt)</summary>
 
```text
Build a one-page Power BI dashboard as a Power BI project (.pbip) with a TMDL
semantic model and a PBIR report. I will open it in Power BI Desktop and refresh it.
 
CONTEXT
I am a BI analyst at an online travel agency (OTA). The accommodation team wants to
know which hotel bookings are lost most often and what to act on first.
 
DATA
File: mart_channel_monthly.csv (2,226 rows)
Columns: arrival_month (date), hotel (City Hotel, Resort Hotel), channel_group (OTA,
Offline agents, Direct, Groups, Corporate, Other), lead_time_group (0-7 days,
8-30 days, 31-90 days, 91-180 days, 181+ days), is_repeated_row (true/false),
bookings, lost_bookings, room_value, lost_room_value
- Keep only is_repeated_row = false.
- Read the numbers and dates with the en-US format.
- Add a sort column for lead_time_group and a column for the arrival year.
 
MEASURES
- Cancellation Rate = SUM(lost_bookings) / SUM(bookings)
- Lost Value Share = SUM(lost_room_value) / SUM(room_value)
- The same measures for OTA only
- OTA Share of Bookings = OTA bookings / all bookings
- OTA rate for January to June 2016 and January to June 2017
Never average the rates. Always calculate them from the sums.
 
DESIGN
- Page 1600 x 900, cream background (#EFEADC), rounded cards, a lot of white space.
- Colors: gold #CBA328 for OTA and lost bookings, brown #5C5346 for text and the dark
  card, ivory #FFFFF0 for cards. Use beige for everything else and brick red only for
  bad differences.
- Font: Segoe UI. Simple English. Every chart needs a title and a short subtitle.
 
LAYOUT
1. Header: small hotel logo, "Hotel Cancellations", the period, and two dropdown
   filters (Hotel, Arrival year).
2. Left: three KPI cards with a half-circle gauge: OTA cancellation rate, OTA room
   value lost (both compared with Direct), and OTA share of bookings.
3. Middle: the title "Where Hotel Bookings Get Lost" and one dark card with the totals
   for all channels. Below the totals, show "Act first": the hotel and lead time group
   with the highest lost OTA room value.
4. Right, main visual: an original isometric drawing of two buildings, City Hotel and
   Resort Hotel. Each has 5 floors, one for each lead time group, with 10 windows per
   floor. Gold windows show the share of OTA bookings lost. Put the exact rate next to
   each floor and use a dark label for the floor with the most value lost. Write the
   drawing as SVG inside a DAX measure, so it changes with the filters.
5. Bottom: OTA cancellation rate by month (2017 in gold), cancellation rate by channel
   (OTA in gold), and a matrix of lost OTA room value by lead time and hotel, where
   darker cells lost more.
6. Footer: repeated rows are excluded, lost bookings include no-shows, and room value
   is an estimate.
 
RULES
- Use only the data in the file. Do not invent targets, forecasts or a currency.
- Use native Power BI visuals for the charts and filters.
 
CHECK
The dashboard must show: 86,635 bookings, 23,983 lost bookings, OTA cancellation rate
35.5%, Direct 14.9%, OTA room value lost 41.7%, City Hotel 36.2%, Resort Hotel 34.2%.
```
 
</details>
 
---
 
### Key Insights
 
**From the data**
1. **Repeated rows change some answers, but not the main one.** With them, the cancellation rate of Groups would be 61.2% instead of 27.2%. For OTAs it is 36.9% instead of 35.5%.
2. **Not every lost booking was cancelled.** 1,193 guests did not come and did not cancel (no-shows). We count them as lost bookings.
 
**By channel**
 
3. **OTAs lose the most bookings.** 35.5% of OTA bookings were lost, 2.4 times the rate of direct bookings (14.9%).
4. **OTAs matter most in value.** They bring 59% of bookings, but 76% of lost bookings and 81% of lost room value.
 
**By lead time (OTA)**
 
5. **Early bookings are lost more often.** The rate is 8.9% for bookings made 0 to 7 days ahead and 51.9% for more than 180 days ahead.
6. **Lead time does not explain everything.** OTAs have a higher rate than Direct in every lead time group. For more than 180 days ahead, it is 51.9% compared with 25.7%.
7. **Most of the loss comes from bookings made more than 30 days ahead.** They are 65% of OTA bookings, but 82% of lost OTA room value.
 
**By hotel (OTA)**
 
8. **Both hotels have the same problem.** The rate is 36.2% in City Hotel and 34.2% in Resort Hotel.
9. **Three groups make half of the loss.** These are City Hotel 31-90 days (19.2%), City Hotel 91-180 days (17.6%) and Resort Hotel 91-180 days (13.2%).
10. **The highest rate is not the first priority.** Resort Hotel bookings made more than 180 days ahead have the highest rate (55.1%), but they are only fourth in lost value.
 
**By time (OTA)**
 
11. **The problem is growing.** From January to June, the rate rose from 31.3% in 2016 to 38.3% in 2017. Bookings grew 32%, but lost room value grew 90%.
12. **August 2017 was the worst month.** It had the highest rate (44.9%) and the highest lost room value (1.11 million).
13. **Many guests cancel early.** 59% of cancelled OTA bookings were cancelled more than 30 days before arrival, so there was still time to sell the room again.
 
---
 
## ⚠️ Limitations
- The data comes from two hotels in Portugal and ends in 2017, so it does not describe other markets.
- Room value is an estimate (average price per night x nights). It is not the revenue of the OTA, and the currency is not given.
- A cancelled room can be sold again, so the real loss is lower than the lost room value.
- The data shows patterns, not causes. We cannot say that booking early makes guests cancel.
- We read the country code "CN" as Canada, because China already has its own code. The main results do not use this column.
 
---
 
### Recommendations
 
| # | What to do | Why | How to check the result |
|---|---|---|---|
| 1 | **Test a reminder to confirm the stay** for City Hotel OTA bookings made 31 to 90 days ahead | This group has the most lost value (19.2%) | Cancellation rate with and without the reminder |
| 2 | **Offer a lower price for a non-refundable booking** made more than 90 days ahead | More than 4 in 10 of these OTA bookings are lost | Cancellation rate and total bookings |
| 3 | **Put cancelled rooms back on sale the same day** | 59% are cancelled more than 30 days before arrival | Share of cancelled rooms sold again |
| 4 | **Prepare for July and August** | These two months in 2017 made 22% of all lost OTA room value | Lost room value in the next summer |
| 5 | **Rank groups by lost value, not only by rate** | The group with the highest rate is only fourth in lost value | A monthly report with both numbers |
| 6 | **Save a booking ID and the reason for cancelling** | We cannot explain the repeated rows or why guests cancel | Share of bookings with both fields filled |
 
---
 
## 🗂️ Project Structure
 
```
Tracking-Hotel-Cancellations-Across-Booking-Channels/
├── README.md
├── Data Cleaning_Tracking Hotel Cancellations Across Booking Channels.ipynb   # Data cleaning in Python
├── Hotel_Bookings_Cleaned.csv                                                 # Clean data, 118,561 rows
├── cleaning_log.csv                                                           # Data issues and actions
├── 1_Create Tables.sql                                                        # Star schema in BigQuery
├── 2_Create Mart.sql                                                          # Summary table for the dashboard
├── 3_Data Validation.sql                                                      # Checks that no booking is lost
├── 4_Analysis and Answering Business Questions.sql                            # Six business questions
├── mart_channel_monthly.csv                                                   # Data mart, 2,226 rows
├── Hotel Cancellations Dashboard.pbix                                         # Power BI dashboard
└── Hotel Cancellations Dashboard.jpg                                          # Dashboard picture
``` 
---

## 👤 Author

**Darrel Christofer**
*(www.linkedin.com/in/darrel-christofer / christoferdarrel@gmail.com)*
