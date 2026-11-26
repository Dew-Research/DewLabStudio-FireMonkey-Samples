unit WeibullProbPlot;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  FMX.Forms,
  FMXTee.Chart,
  FMXTee.Procs,
  FMXTee.Engine,
  FMXTee.Series,
  FMXTee.RadioGroup,
  Fmx.StdCtrls,
  FMX.Header,
  FMX.Dialogs,
  FMX.DialogService,
  Basic_Form,
  FMXTee.Tools,
  FMX.Controls,
  FMX.Layouts,
  FMX.Memo,
  FMX.Types,
  FMXTee.Editor.Chart,
  MtxVec, Math387,
  MtxExpr, StatSeries, FMXTee.Editor.Stroke, FMXTee.Editor.Brush, FMX.ScrollBox,
  FMX.Controls.Presentation, FMX.Memo.Types;


type
  TfrmWeibullProb = class(TfrmBasic)
    Panel2: TPanel;
    Button1: TButton;
    Chart1: TChart;
    Button2: TButton;
    GridBandTool1: TGridBandTool;
    Button3: TButton;
    procedure Button2Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Private declarations }
    Data,X,Y: Vector;
    MinX,MaxX, MinY, MaxY: TSample;
    ProbSeries: TStatProbSeries;
    procedure Recalc;
  public
    { Public declarations }
  end;

var
  frmWeibullProb: TfrmWeibullProb;

implementation

Uses  FmxMtxVecTee, Statistics, StatProbPlots, StatRandom, AbstractMtxVec;

{$R *.FMX}

procedure TfrmWeibullProb.Button2Click(Sender: TObject);
begin
  TChartEditForm.Edit(Self, ProbSeries);
end;

procedure TfrmWeibullProb.Button3Click(Sender: TObject);
begin
  TStrokeEditor.Edit(Self, ProbSeries.SlopePen);
//  ButtonPen1.LinkPen(ProbSeries.SlopePen);
end;

procedure TfrmWeibullProb.Button1Click(Sender: TObject);
var Defaults: TArray<string>;
begin
  Defaults := ['100', FormatFloat('0.00',3.0), FormatFloat('0.00',2.2)];
  TDialogService.InputQuery('Weibull data', ['Number of points to be generated : ', 'a: ', 'b: '], Defaults,
    procedure(const AResult: TModalResult; const AValues: array of string)
    var ResStr: TArray<string>;
        a,b: TSample;
        i: Integer;
    begin
      ResStr := Copy(Defaults);
      if AResult = mrOk then
        for i := 0 to High(ResStr) do ResStr[i] := AValues[i];
      try
        Data.Size(StrToInt(ResStr[0]));
      except
        Data.Size(100);
      end;
      try
        a := StrToFloat(ResStr[1]);
      except
        a := 3.0;
      end;
      try
        b := StrToFloat(ResStr[2]);
      except
        b := 2.2;
      end;
      RandomWeibull(a,b,Data);
      Recalc;
    end);
end;

procedure TfrmWeibullProb.Recalc;
begin
  StatWeibullPlot(Data,X,Y,MinX,MaxX,MinY,MaxY,false);
  ProbSeries.MinX := MinX;
  ProbSeries.MaxX := MaxX;
  ProbSeries.MinY := MinY;
  ProbSeries.MaxY := MaxY;
  DrawValues(X,Y,ProbSeries);
end;

procedure TfrmWeibullProb.FormCreate(Sender: TObject);
begin
  inherited;
  { Setup probability plot series and special axis label tool }
  Chart1.Tools.Clear;
  Chart1.FreeAllSeries(nil);
  ProbSeries := TStatProbSeries.Create(Chart1);
  ProbSeries.Title := 'Probability';
  ProbSeries.ParentChart := Chart1;
  ProbSeries.SlopePen.Color := TAlphaColors.Black;

  With Memo1.Lines do
  begin
    Clear;
    Add('Weibull probability plot');
    Add(chr(13));
    Add('The TStatSpecialSeries can be used to plot the Weibull probability Chart. '+
        'Most properties can be customized (click the "Edit" button)');
  end;
  Data.Size(100);
  RandomWeibull(3,2.2,Data);
  Recalc;
end;

initialization
  RegisterClass(TfrmWeibullProb);

end.
