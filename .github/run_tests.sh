#!/usr/bin/env bash
# Run all tests. From the project folder: bash .github/run_tests.sh

GODOT=${GODOT:-godot}
failed=0

# scenes that print PASS or FAIL
TESTS="AttackRangeTest BaseAttackTest BaseStateTest FindPathTest HpBarTest
IncomeEscalationTest PlayerEconomyTest turn_counter_test UnitDataTest"

# game scenes that only need to open without script errors
SCREENS="intro main_menu battle_map"

# open a scene for a few frames and keep what it prints
run_scene() {
	timeout 60 "$GODOT" --headless --path . "res://scenes/$1.tscn" --quit-after 60 2>&1
}

# load the images and sounds first
"$GODOT" --headless --path . --import > /dev/null 2>&1

for name in $TESTS; do
	output=$(run_scene "$name")
	if [ $? -ne 0 ] || echo "$output" | grep -qE "FAIL:|SCRIPT ERROR" || ! echo "$output" | grep -q "PASS:"; then
		echo "FAILED  $name"
		echo "$output"
		failed=1
	else
		echo "ok      $name"
	fi
done

for name in $SCREENS; do
	output=$(run_scene "$name")
	if [ $? -ne 0 ] || echo "$output" | grep -qE "SCRIPT ERROR|Failed loading"; then
		echo "FAILED  $name"
		echo "$output"
		failed=1
	else
		echo "ok      $name"
	fi
done

exit $failed
