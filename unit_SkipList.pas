unit unit_SkipList;

interface

uses
  SysUtils;

const
  MaxLevel = 16;    // ~lg(MaxInt)
  SkipProbability = 0.5;  // probability of promoting a node to the next level

type

  PNode = ^TNode;

  TNode = record
    Key : integer;
    Next: array of PNode;
    Data: string;
  end;

  TNodeArray = array[0..MaxLevel - 1] of PNode;

  TSkipList = class
  private
    FHead, FTail: PNode;
    FLevel : Byte;
    FCount : Integer;

    FCurrent: PNode;

    function MakeNode(lvl, Value: Integer):PNode;
    function RandomLevel: Integer;
    procedure DeleteNode(var x: PNode);
    function GetEOF: Boolean;
  public
    constructor Create;
    destructor  Destroy; override;

    procedure Insert(AKey: Integer;const NewValue: string);
    function  Search(Akey: Integer):string;
    procedure Delete(AKey : Integer);
    procedure First;
    procedure Next;
    function  Value: string;

    property EOF: Boolean read GetEOF;
    property Count: Integer read FCount;
  end;

implementation

{ TSkipList }

constructor TSkipList.Create;
var
  i: Integer;
begin
  inherited;
  FHead := MakeNode(MaxLevel, -MaxInt);
  FTail := MakeNode(MaxLevel, MaxInt);
  for i := 0 to MaxLevel - 1 do
    FHead.Next[i] := FTail;
  FLevel := 1;
  FCount := 0;

  {$IFDEF DEBUG}
    FHead.Data := 'BEGIN';
    FTail.Data := 'END';
  {$ENDIF}
end;

procedure TSkipList.Delete(AKey: Integer);
var
  i: Integer;
  x: PNode;
  Left: TNodeArray;
begin
  x := FHead;
  for i := FLevel - 1 downto 0 do
  begin
    while x.Next[i].Key < AKey do
      x := x.Next[i];
    Left[i] := x;
  end;

  x := x.Next[0];
  if x.Key = AKey then
  begin
    for i := 0 to FLevel - 1 do
    begin
      if Left[i].Next[i] <> x then Break;
      Left[i].Next[i] := x.Next[i];
    end;

    DeleteNode(x);
    Dec(FCount);

    while (FLevel > 1) and (FHead.Next[FLevel - 1] = FTail) do
      Dec(FLevel);
  end;
end;

procedure TSkipList.DeleteNode(var x: PNode);
begin
  SetLength(x.Next, 0);
  Dispose(x);
end;

procedure TSkipList.First;
begin
  FCurrent := FHead.Next[0];
end;

destructor TSkipList.Destroy;
var
  x: PNode;
begin
  First;
  while not GetEof do
  begin
    x := FCurrent;
    Next;
    DeleteNode(x);
  end;
  DeleteNode(FCurrent);
  DeleteNode(FHead);

  inherited Destroy;
end;

function TSkipList.GetEOF: Boolean;
begin
  Result := FCurrent.Key = MaxInt;
end;

procedure TSkipList.Insert(AKey: Integer;const NewValue: string);
var
  i, lvl: Integer;
  x: PNode;
  Left: TNodeArray;
begin
  x := FHead;
  for i := FLevel - 1 downto 0 do
  begin
    while x.Next[i].Key < AKey do
      x := x.Next[i];
    Left[i] := x;
  end;

  x := x.Next[0];
  if x.Key = AKey then
     x.Data := NewValue
  else begin
    lvl := RandomLevel;

    x := MakeNode(lvl, AKey);
    x.Data := NewValue;

    if lvl > FLevel then
    begin
      for i := FLevel to lvl - 1 do
        Left[i] := FHead;
      FLevel := lvl;
    end;

    for i := 0 to lvl - 1 do
    begin
      x.Next[i] := Left[i].Next[i];
      Left[i].Next[i] := x;
    end;

    Inc(FCount);
  end;
end;

function TSkipList.MakeNode(lvl, Value: Integer):PNode;
begin
  Result := New(PNode);
  SetLength(Result.Next, lvl);
  Result.Key := Value;
end;

procedure TSkipList.Next;
begin
  FCurrent := FCurrent.Next[0];
end;

function TSkipList.RandomLevel: Integer;
begin
  Result := 1;
  while (Random(2) = 0) and (Result < MaxLevel) do
    Inc(Result);
end;

function TSkipList.Search(Akey: Integer): string;
var
  i: Integer;
  x: PNode;
begin
  x := FHead;
  for i := FLevel - 1 downto 0 do
    while x.Next[i].Key < AKey do
      x := x.Next[i];
  x := x.Next[0];
  if x.Key = AKey then
  begin
    FCurrent := x;
    Result := x.Data;
  end
  else
  begin
    FCurrent := nil;
    Result := '';
  end;
end;

function TSkipList.Value: string;
begin
  if FCurrent <> nil then
    Result := FCurrent.Data
  else
    Result := 'NIL';
end;

end.
