def remove_duplicates(s: str) -> str:
    result = ""
    for ch in s:
        if ch not in result:
            result += ch
    return result


if __name__ == "__main__":
    tests = ["programming", "aabbcc", "hello", "python"]
    for t in tests:
        print(f"{t} -> {remove_duplicates(t)}")