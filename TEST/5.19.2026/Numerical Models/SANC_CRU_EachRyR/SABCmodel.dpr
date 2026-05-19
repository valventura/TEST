program SABCmodel;

uses
  Vcl.Forms,
  uSANCmodel in 'uSANCmodel.pas' {Form1},
  parameters in 'parameters.pas',
  UPlot2 in 'UPlot2.pas' {FPlot},
  uImage in 'uImage.pas' {fImage},
  uScan in 'uScan.pas' {fScan},
  PlotNames in 'PlotNames.pas' {fPlotNames},
  uCheck in 'uCheck.pas',
  myMath in 'myMath.pas',
  uFit2 in 'uFit2.pas',
  uMeasure in 'uMeasure.pas' {fMeasure},
  uCmap in 'uCmap.pas' {fCmap},
  uImage2 in 'uImage2.pas' {fImage2},
  uParams in 'uParams.pas' {fParams},
  uTest in 'uTest.pas' {fTest},
  uLoop in 'uLoop.pas' {fLoop};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TFPlot, FPlot);
  Application.CreateForm(TfImage, fImage);
  Application.CreateForm(TfScan, fScan);
  Application.CreateForm(TfPlotNames, fPlotNames);
  Application.CreateForm(TfMeasure, fMeasure);
  Application.CreateForm(TfCmap, fCmap);
  Application.CreateForm(TfCmap, fCmap);
  Application.CreateForm(TfImage2, fImage2);
  Application.CreateForm(TfParams, fParams);
  Application.CreateForm(TfTest, fTest);
  Application.CreateForm(TfLoop, fLoop);
  Application.Run;
end.
