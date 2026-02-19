program test_SkipList;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  unit_SkipList in 'unit_SkipList.pas';

var
  TestsPassed, TestsFailed: Integer;

procedure Check(Condition: Boolean; const TestName: string);
begin
  if Condition then
  begin
    Writeln('  PASS: ', TestName);
    Inc(TestsPassed);
  end
  else
  begin
    Writeln('  FAIL: ', TestName);
    Inc(TestsFailed);
  end;
end;

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

procedure Test_EmptyListCountIsZero;
var
  List: TSkipList;
begin
  Writeln('Test_EmptyListCountIsZero');
  List := TSkipList.Create;
  try
    Check(List.Count = 0, 'Count is 0');
  finally
    List.Free;
  end;
end;

procedure Test_EmptyListIterationIsImmediate;
var
  List: TSkipList;
begin
  Writeln('Test_EmptyListIterationIsImmediate');
  List := TSkipList.Create;
  try
    List.First;
    Check(List.EOF, 'EOF is true on empty list');
  finally
    List.Free;
  end;
end;

procedure Test_InsertSingleElement;
var
  List: TSkipList;
begin
  Writeln('Test_InsertSingleElement');
  List := TSkipList.Create;
  try
    List.Insert(42, 'hello');
    Check(List.Count = 1, 'Count is 1');
    Check(List.Search(42) = 'hello', 'Search returns correct value');
  finally
    List.Free;
  end;
end;

procedure Test_InsertMultipleElements;
var
  List: TSkipList;
begin
  Writeln('Test_InsertMultipleElements');
  List := TSkipList.Create;
  try
    List.Insert(3, 'three');
    List.Insert(1, 'one');
    List.Insert(2, 'two');
    Check(List.Count = 3, 'Count is 3');
    Check(List.Search(1) = 'one', 'Search key 1');
    Check(List.Search(2) = 'two', 'Search key 2');
    Check(List.Search(3) = 'three', 'Search key 3');
  finally
    List.Free;
  end;
end;

procedure Test_InsertDuplicateKeyUpdatesValue;
var
  List: TSkipList;
begin
  Writeln('Test_InsertDuplicateKeyUpdatesValue');
  List := TSkipList.Create;
  try
    List.Insert(10, 'original');
    List.Insert(10, 'updated');
    Check(List.Count = 1, 'Count stays 1 after duplicate insert');
    Check(List.Search(10) = 'updated', 'Value is updated');
  finally
    List.Free;
  end;
end;

procedure Test_SearchMissReturnsEmptyString;
var
  List: TSkipList;
begin
  Writeln('Test_SearchMissReturnsEmptyString');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    Check(List.Search(99) = '', 'Search for missing key returns empty string');
  finally
    List.Free;
  end;
end;

procedure Test_SearchMissOnEmptyList;
var
  List: TSkipList;
begin
  Writeln('Test_SearchMissOnEmptyList');
  List := TSkipList.Create;
  try
    Check(List.Search(1) = '', 'Search on empty list returns empty string');
  finally
    List.Free;
  end;
end;

procedure Test_ValueAfterSearchHit;
var
  List: TSkipList;
begin
  Writeln('Test_ValueAfterSearchHit');
  List := TSkipList.Create;
  try
    List.Insert(5, 'five');
    List.Search(5);
    Check(List.Value = 'five', 'Value returns data after successful search');
  finally
    List.Free;
  end;
end;

procedure Test_ValueAfterSearchMiss;
var
  List: TSkipList;
begin
  Writeln('Test_ValueAfterSearchMiss');
  List := TSkipList.Create;
  try
    List.Insert(5, 'five');
    List.Search(99);
    Check(List.Value = 'NIL', 'Value returns NIL after failed search');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteExistingKey;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteExistingKey');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    List.Insert(2, 'two');
    List.Insert(3, 'three');
    List.Delete(2);
    Check(List.Count = 2, 'Count is 2 after delete');
    Check(List.Search(2) = '', 'Deleted key not found');
    Check(List.Search(1) = 'one', 'Key 1 still present');
    Check(List.Search(3) = 'three', 'Key 3 still present');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteNonExistingKeyIsNoOp;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteNonExistingKeyIsNoOp');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    List.Delete(99);
    Check(List.Count = 1, 'Count unchanged after deleting missing key');
    Check(List.Search(1) = 'one', 'Existing key unaffected');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteOnEmptyList;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteOnEmptyList');
  List := TSkipList.Create;
  try
    List.Delete(1);
    Check(List.Count = 0, 'Count stays 0');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteOnlyElement;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteOnlyElement');
  List := TSkipList.Create;
  try
    List.Insert(42, 'data');
    List.Delete(42);
    Check(List.Count = 0, 'Count is 0 after deleting only element');
    Check(List.Search(42) = '', 'Deleted element not found');
    List.First;
    Check(List.EOF, 'List is empty after deleting only element');
  finally
    List.Free;
  end;
end;

procedure Test_IterationOrderIsSorted;
var
  List: TSkipList;
  Prev, Cur: Integer;
  Sorted: Boolean;
begin
  Writeln('Test_IterationOrderIsSorted');
  List := TSkipList.Create;
  try
    List.Insert(50, 'fifty');
    List.Insert(10, 'ten');
    List.Insert(30, 'thirty');
    List.Insert(20, 'twenty');
    List.Insert(40, 'forty');

    Sorted := True;
    Prev := -MaxInt;
    List.First;
    while not List.EOF do
    begin
      // Extract key by parsing the value string
      // Instead, we check ordering via sequential Value reads
      List.Next;
    end;

    // Verify by searching each and checking iteration produces sorted values
    List.First;
    Check(not List.EOF, 'List is not empty');
    Check(List.Value = 'ten', 'First element is key 10');
    List.Next;
    Check(List.Value = 'twenty', 'Second element is key 20');
    List.Next;
    Check(List.Value = 'thirty', 'Third element is key 30');
    List.Next;
    Check(List.Value = 'forty', 'Fourth element is key 40');
    List.Next;
    Check(List.Value = 'fifty', 'Fifth element is key 50');
    List.Next;
    Check(List.EOF, 'EOF after last element');
  finally
    List.Free;
  end;
end;

procedure Test_InsertAndDeleteMany;
var
  List: TSkipList;
  i: Integer;
begin
  Writeln('Test_InsertAndDeleteMany');
  List := TSkipList.Create;
  try
    // Insert 1000 elements
    for i := 1 to 1000 do
      List.Insert(i, 'val' + IntToStr(i));
    Check(List.Count = 1000, 'Count is 1000 after mass insert');

    // Verify a sample
    Check(List.Search(1) = 'val1', 'First element found');
    Check(List.Search(500) = 'val500', 'Middle element found');
    Check(List.Search(1000) = 'val1000', 'Last element found');

    // Delete all odd keys
    for i := 1 to 1000 do
      if Odd(i) then
        List.Delete(i);
    Check(List.Count = 500, 'Count is 500 after deleting odd keys');

    // Verify odds are gone, evens remain
    Check(List.Search(1) = '', 'Odd key 1 deleted');
    Check(List.Search(2) = 'val2', 'Even key 2 remains');
    Check(List.Search(999) = '', 'Odd key 999 deleted');
    Check(List.Search(1000) = 'val1000', 'Even key 1000 remains');

    // Delete the rest
    for i := 1 to 1000 do
      if not Odd(i) then
        List.Delete(i);
    Check(List.Count = 0, 'Count is 0 after deleting all');

    List.First;
    Check(List.EOF, 'List is empty');
  finally
    List.Free;
  end;
end;

procedure Test_InsertReverseOrder;
var
  List: TSkipList;
  i: Integer;
begin
  Writeln('Test_InsertReverseOrder');
  List := TSkipList.Create;
  try
    for i := 100 downto 1 do
      List.Insert(i, IntToStr(i));
    Check(List.Count = 100, 'Count is 100');

    // Iteration should still be in ascending order
    List.First;
    Check(List.Value = '1', 'First value is 1');

    // Walk to the end
    for i := 1 to 99 do
      List.Next;
    Check(List.Value = '100', 'Last value is 100');
    List.Next;
    Check(List.EOF, 'EOF after last');
  finally
    List.Free;
  end;
end;

procedure Test_ReinsertAfterDelete;
var
  List: TSkipList;
begin
  Writeln('Test_ReinsertAfterDelete');
  List := TSkipList.Create;
  try
    List.Insert(5, 'first');
    List.Delete(5);
    Check(List.Count = 0, 'Count is 0 after delete');

    List.Insert(5, 'second');
    Check(List.Count = 1, 'Count is 1 after reinsert');
    Check(List.Search(5) = 'second', 'Reinserted value is correct');
  finally
    List.Free;
  end;
end;

procedure Test_NegativeKeys;
var
  List: TSkipList;
begin
  Writeln('Test_NegativeKeys');
  List := TSkipList.Create;
  try
    List.Insert(-10, 'neg10');
    List.Insert(0, 'zero');
    List.Insert(10, 'pos10');
    Check(List.Count = 3, 'Count is 3');
    Check(List.Search(-10) = 'neg10', 'Negative key found');
    Check(List.Search(0) = 'zero', 'Zero key found');
    Check(List.Search(10) = 'pos10', 'Positive key found');

    // Check order
    List.First;
    Check(List.Value = 'neg10', 'First is negative key');
    List.Next;
    Check(List.Value = 'zero', 'Second is zero');
    List.Next;
    Check(List.Value = 'pos10', 'Third is positive key');
    List.Next;
    Check(List.EOF, 'EOF');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteFirstElement;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteFirstElement');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    List.Insert(2, 'two');
    List.Insert(3, 'three');
    List.Delete(1);
    Check(List.Count = 2, 'Count is 2');

    List.First;
    Check(List.Value = 'two', 'New first element is two');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteLastElement;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteLastElement');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    List.Insert(2, 'two');
    List.Insert(3, 'three');
    List.Delete(3);
    Check(List.Count = 2, 'Count is 2');

    List.First;
    List.Next;
    Check(List.Value = 'two', 'Last element is now two');
    List.Next;
    Check(List.EOF, 'EOF after two');
  finally
    List.Free;
  end;
end;

procedure Test_DeleteMiddleElement;
var
  List: TSkipList;
begin
  Writeln('Test_DeleteMiddleElement');
  List := TSkipList.Create;
  try
    List.Insert(1, 'one');
    List.Insert(2, 'two');
    List.Insert(3, 'three');
    List.Delete(2);
    Check(List.Count = 2, 'Count is 2');

    List.First;
    Check(List.Value = 'one', 'First is one');
    List.Next;
    Check(List.Value = 'three', 'Second is three (middle deleted)');
    List.Next;
    Check(List.EOF, 'EOF');
  finally
    List.Free;
  end;
end;

procedure Test_MultipleUpdates;
var
  List: TSkipList;
begin
  Writeln('Test_MultipleUpdates');
  List := TSkipList.Create;
  try
    List.Insert(1, 'v1');
    List.Insert(1, 'v2');
    List.Insert(1, 'v3');
    Check(List.Count = 1, 'Count stays 1 through updates');
    Check(List.Search(1) = 'v3', 'Value reflects last update');
  finally
    List.Free;
  end;
end;

procedure Test_EmptyStringData;
var
  List: TSkipList;
begin
  Writeln('Test_EmptyStringData');
  List := TSkipList.Create;
  try
    List.Insert(1, '');
    Check(List.Count = 1, 'Count is 1');
    Check(List.Search(1) = '', 'Empty string data stored correctly');

    // Verify via iteration
    List.First;
    Check(List.Value = '', 'Value returns empty string');
    Check(not List.EOF, 'Not at EOF');
  finally
    List.Free;
  end;
end;

procedure Test_LargeKeys;
var
  List: TSkipList;
begin
  Writeln('Test_LargeKeys');
  List := TSkipList.Create;
  try
    List.Insert(MaxInt - 1, 'near-max');
    List.Insert(-MaxInt + 1, 'near-min');
    Check(List.Count = 2, 'Count is 2');
    Check(List.Search(MaxInt - 1) = 'near-max', 'Near-max key found');
    Check(List.Search(-MaxInt + 1) = 'near-min', 'Near-min key found');

    List.First;
    Check(List.Value = 'near-min', 'Smallest key comes first');
    List.Next;
    Check(List.Value = 'near-max', 'Largest key comes second');
  finally
    List.Free;
  end;
end;

procedure Test_StressRandomInsertDelete;
var
  List: TSkipList;
  i, n: Integer;
begin
  Writeln('Test_StressRandomInsertDelete');
  List := TSkipList.Create;
  try
    Randomize;
    // Insert 5000 sequential keys
    n := 5000;
    for i := 1 to n do
      List.Insert(i, 'v' + IntToStr(i));
    Check(List.Count = n, 'Count is 5000 after insert');

    // Delete every third element
    for i := 1 to n do
      if (i mod 3) = 0 then
        List.Delete(i);

    Check(List.Count = n - (n div 3), 'Count correct after deleting every 3rd');

    // Verify sorted order via iteration
    List.First;
    i := 0;
    while not List.EOF do
    begin
      Inc(i);
      List.Next;
    end;
    Check(i = List.Count, 'Iteration count matches Count property');
  finally
    List.Free;
  end;
end;

procedure Test_CountAfterMixedOperations;
var
  List: TSkipList;
begin
  Writeln('Test_CountAfterMixedOperations');
  List := TSkipList.Create;
  try
    List.Insert(1, 'a');   // count = 1
    List.Insert(2, 'b');   // count = 2
    List.Insert(3, 'c');   // count = 3
    List.Delete(2);        // count = 2
    List.Insert(4, 'd');   // count = 3
    List.Insert(1, 'aa');  // update, count = 3
    List.Delete(99);       // no-op, count = 3
    List.Delete(3);        // count = 2
    Check(List.Count = 2, 'Count is 2 after mixed operations');
    Check(List.Search(1) = 'aa', 'Key 1 has updated value');
    Check(List.Search(4) = 'd', 'Key 4 present');
  finally
    List.Free;
  end;
end;

// ---------------------------------------------------------------------------
// Runner
// ---------------------------------------------------------------------------

begin
  TestsPassed := 0;
  TestsFailed := 0;

  try
    Test_EmptyListCountIsZero;
    Test_EmptyListIterationIsImmediate;
    Test_InsertSingleElement;
    Test_InsertMultipleElements;
    Test_InsertDuplicateKeyUpdatesValue;
    Test_SearchMissReturnsEmptyString;
    Test_SearchMissOnEmptyList;
    Test_ValueAfterSearchHit;
    Test_ValueAfterSearchMiss;
    Test_DeleteExistingKey;
    Test_DeleteNonExistingKeyIsNoOp;
    Test_DeleteOnEmptyList;
    Test_DeleteOnlyElement;
    Test_IterationOrderIsSorted;
    Test_InsertAndDeleteMany;
    Test_InsertReverseOrder;
    Test_ReinsertAfterDelete;
    Test_NegativeKeys;
    Test_DeleteFirstElement;
    Test_DeleteLastElement;
    Test_DeleteMiddleElement;
    Test_MultipleUpdates;
    Test_EmptyStringData;
    Test_LargeKeys;
    Test_StressRandomInsertDelete;
    Test_CountAfterMixedOperations;
  except
    on E: Exception do
    begin
      Writeln;
      Writeln('UNHANDLED EXCEPTION: ', E.ClassName, ': ', E.Message);
      Inc(TestsFailed);
    end;
  end;

  Writeln;
  Writeln('========================================');
  Writeln('  Passed: ', TestsPassed);
  Writeln('  Failed: ', TestsFailed);
  Writeln('  Total:  ', TestsPassed + TestsFailed);
  Writeln('========================================');

  if TestsFailed > 0 then
    ExitCode := 1
  else
    ExitCode := 0;
end.
