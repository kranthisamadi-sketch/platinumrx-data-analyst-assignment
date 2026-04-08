def minutes_to_human(total_minutes: int) -> str:
    hours = total_minutes // 60
    minutes = total_minutes % 60
    return f"{hours} hrs {minutes} minutes"


if __name__ == "__main__":
    test_values = [130, 110, 45, 0]
    for m in test_values:
        print(f"{m} -> {minutes_to_human(m)}")