unit QQPlot;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  FMX.Forms,
  FMX.Dialogs,
  FMX.DialogService,
  FMX.Objects,
  FMXTee.Chart,FMXTee.Procs,FMXTee.Engine,FMXTee.Series,FMXTee.RadioGroup,
  Fmx.StdCtrls,
  FMX.Header,
  Basic_Form, FMXTee.Tools, FMX.Controls, FMX.Layouts, FMX.Memo, FMX.Types,
  MtxVec, Math387, MtxExpr, FMXTee.Editor.Stroke, StatSeries, FMXTee.Editor.Chart,
  FMXTee.Editor.Series.Custom;

//**   Basic_Form, TeEngine, TeeTools, Series, StatSeries,
//**   TeeProcs, Chart, StdCtrls, ExtCtrls, TeCanvas, TeePenDlg, MtxVec, Math387,
//**   MtxExpr;




type
  TfrmQQPlot = class(TfrmBasic)
    Panel2: TPanel;
    Chart1: TChart;
    Button1: TButton;
    Button2: TButton;
    GridBandTool1: TGridBandTool;
    Button3: TButton;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Private declarations }
    Data: Vector;
    X,Y: Vector;
    minX,MaxX,MinY,MaxY: TSample;
    ProbSeries: TStatProbSeries;
    procedure Recalc;
  public
    { Public declarations }
  end;

var
  frmQQPlot: TfrmQQPlot;

implementation
{$R *.FMX}

Uses  FmxMtxVecTee, StatProbPlots;

procedure TfrmQQPlot.Button1Click(Sender: TObject);
begin
   TChartEditForm.Edit(Self, ProbSeries);
end;

procedure TfrmQQPlot.FormCreate(Sender: TObject);
begin
  inherited;
  { Setup probability plot series and special axis label tool }
  Chart1.FreeAllSeries(nil);
  ProbSeries := TStatProbSeries.Create(Chart1);
  ProbSeries.Title := 'Probability';
  ProbSeries.ParentChart := Chart1;
  ProbSeries.SlopePen.Color := TAlphaColors.Black;

  With Memo1.Lines do
  begin
    Clear;
    Add('The Quantile-Quantile plot');
    Add(chr(13));
    Add('The TStatSpecialSeries can be used to plot the Quantile-Quantile Chart. '+
        'Most properties can be customized (click the "Edit" button)');
  end;
//  ButtonPen1.LinkPen(ProbSeries.SlopePen);

  x.Size(0);
  y.Size(0);
  With Data do
  begin
    Size(100);
    RandGauss(5,0.1);
  end;
  Recalc;
end;

procedure TfrmQQPlot.Button2Click(Sender: TObject);
var Defaults: TArray<string>;
begin
  Defaults := ['100', FormatFloat('0.00',3.5), FormatFloat('0.00',0.1)];
  TDialogService.InputQuery('Normal data', ['Number of points to be generated : ', 'Mu (average) : ', 'Sigma (Std.dev.) : '], Defaults,
    procedure(const AResult: TModalResult; const AValues: array of string)
    var ResStr: TArray<string>;
        Mu,Sigma: TSample;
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
        Mu := StrToFloat(ResStr[1]);
      except
        Mu := 3.5;
      end;
      try
        Sigma := StrToFloat(ResStr[2]);
      except
        Sigma := 0.1;
      end;
      Data.RandGauss(Mu,Sigma);
      Recalc;
    end);
end;

procedure TfrmQQPlot.Button3Click(Sender: TObject);
begin
  TStrokeEditor.Edit(Self, ProbSeries.SlopePen);
end;

procedure TfrmQQPlot.Recalc;
begin
  StatQQPlot(Data,X,Y,MinX,MaxX,MinY,MaxY,false);
  ProbSeries.MinX := MinX;
  ProbSeries.MaxX := MaxX;
  ProbSeries.MinY := MinY;
  ProbSeries.MaxY := MaxY;
  DrawValues(X,Y,ProbSeries);
end;

initialization
  RegisterClass(TfrmQQPlot);

end.
