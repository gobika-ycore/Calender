import json

def update_calendar():
    # Read the calendar data
    with open('assets/calendar_data.json', 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # Process each month
    for month in data['months']:
        month_num = month.get('monthEn')
        # Skip January (month_num == 1)
        if month_num == 1:
            continue
            
        # Process each day in the month
        for day in month['days']:
            # Check if the day is 15th, 16th, or 17th
            if day['englishDay'] in [15, 16, 17]:
                # Clear the events array and add black color style
                day['events'] = []
                day['textColor'] = 'black'
    
    # Save the modified data back to the file
    with open('assets/calendar_data.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2, ensure_ascii=False)
    
    print("Calendar has been updated. The 15th, 16th, and 17th of all months (except January) now have black text color and no holidays.")

if __name__ == "__main__":
    update_calendar()
