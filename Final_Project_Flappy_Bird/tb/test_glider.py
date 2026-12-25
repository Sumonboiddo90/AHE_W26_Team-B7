"""Check every 10-bit offset against the original folded-glider predicate."""
for dy in range(1024):
    edge = dy if dy < 8 else (15 - dy) & 1023
    folded = (dy & 7) ^ (7 if dy & 8 else 0)
    for dx in range(1024):
        old = dx < 24 and dy < 16 and dx <= edge * 3 + 2
        new = dx < 24 and dy < 16 and (dx & 31) <= folded * 3 + 2
        if old != new:
            raise AssertionError((dx, dy))
print("PASS 1048576 offset pairs, arithmetic comparison only")
