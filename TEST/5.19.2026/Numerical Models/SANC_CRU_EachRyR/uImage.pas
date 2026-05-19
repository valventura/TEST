unit uImage;

interface

uses
  Windows, Messages, SysUtils,
  Variants, Classes, Graphics, Controls, Forms,
  Dialogs,
  Parameters,
  uScan,
//  uCheck,
  StdCtrls, ExtCtrls,
  uCmap,
  uImage2,
  math

  ;

type
  TfImage = class(TForm)
    Label9: TLabel;
    Label10: TLabel;
    Edit7: TEdit;
    Edit8: TEdit;
    Label8: TLabel;
    Edit6: TEdit;
    Button1: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    RadioGroup1: TRadioGroup;
    Button2: TButton;
    Button19: TButton;
    Button20: TButton;
    Label18: TLabel;
    Edit13: TEdit;
    Button3: TButton;
    Edit4: TEdit;
    Label4: TLabel;
    Label5: TLabel;
    Edit5: TEdit;
    RadioGroup2: TRadioGroup;
    CheckBox3: TCheckBox;
    Button7: TButton;
    Button8: TButton;
    CheckBox4: TCheckBox;
    Edit9: TEdit;
    Label6: TLabel;
    Edit10: TEdit;
    Label7: TLabel;
    CheckBox8: TCheckBox;
    Button5: TButton;
    Label13: TLabel;
    Edit14: TEdit;
    Label11: TLabel;
    CheckBox5: TCheckBox;
    CheckBox1: TCheckBox;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button19Click(Sender: TObject);
    procedure Button20Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
//    procedure RadioGroup3Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure CheckBox3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fImage: TfImage;

procedure Set_image;
procedure Free_Memory_image;
procedure Update_Image;




var
RGB0:TRGBTriple;

var
ImageOut_t1, ImageOut_t2: double;
ImageOut_t1_t2_boo: boolean;
Export_Images_boo:boolean;

var
Max_JSR,
Kd_display_sub, Max_display_sub, Min_display_sub:double;
procedure setup_image_export;

var
FontSize1: integer;

procedure SaveBitmap1(DirAndFnameStr: string);

// bitmaps
var
Bitmap1:TBitmap;
Bitmap_scan1:TBitmap;
Bitmap1_have_been_created:boolean;


implementation

{$R *.dfm}

uses uSANCmodel;




// EXPORT Images
var
ExportRate, ExportSamplingi:integer;
ExportName: string;

//  redraw_image1_boo,   redraw_image2_boo: boolean;


//  VISUALIZATION ///////////////////////////

// painting Ca and JSR
var
Pixels_per_RyR, Pixels_per_voxel:integer;
X_offset_paint_JSR_pixels, Y_offset_paint_JSR_pixels: integer;
JSR_pixel_size_paint: integer;
ShowCaSensor: boolean;

// scan lines
DoScanLine_boo: boolean;
ScanLine_along_X_boo:boolean;
ScanLine_timei:integer;
ScanLine_atX, ScanLine_atY: integer;



procedure SaveBitmap1(DirAndFnameStr: string);
begin
    Bitmap1.SaveToFile(DirAndFnameStr);
end;

procedure Free_Memory_image;
begin
    if Bitmap1_have_been_created then Bitmap1.free;
      Bitmap1_have_been_created:=false;
end;



Procedure CreateBitMap(var Bitmap:TBitmap; Image:TImage); ///////////////////
  begin
   // redraw_image1_boo:=true;
  //  redraw_image2_boo:=true;
    Image.Width:= xGridLen*Pixels_per_voxel;
    Image.Height:=yGridLen*Pixels_per_voxel+ 30;  // + for text size
//    round(FontSize1*16/12)+20;// add form space for text

    fImage2.Width:=  Image.Width +25;
//    16 pixels is equal to 12 points.
    fImage2.Height:=Image.Height +60; // form size including top of the form


  Bitmap := TBitmap.Create;
    Bitmap.PixelFormat := pf24bit;
    Bitmap.Width  := Image.Width;
    Bitmap.Height := Image.Height;

      FontSize1:= StrToInt(fImage.edit14.Text);
      //    Bitmapi.Canvas.Font.Name := 'Arial';
      Bitmap1.Canvas.Font.Color := clBlack; //clWhite;
      Bitmap1.Canvas.Font.Size := FontSize1; // //10;
      Bitmap1.Canvas.Font.Style:=[fsBold];
  //  Bitmap.Canvas.Font.Style := [fsItalic];
      Bitmap1.Canvas.Brush.Color:= clWhite;//  clBlack;
      Bitmap1.Canvas.Pen.Color:= clWhite;// clBlack;


  end;




Procedure ColorCRUs(var Bitmap:TBitmap);
var
color1, intens1_int:integer;
CRUi: integer;
voxeli:integer;
i, j, y1, y2, x1, x2:integer;
N : integer;
// SizeMax2: integer;

// fine CRU struture= coloring each RyR in the last voxel if it is not fully filled with 16 RyRs
procedure colorOneRyR;
begin
   dec(N);
   if N>=0 then
   begin
    if Pixels_per_RyR = 1 then
     Bitmap.Canvas.Pixels[x2+i, y2+j]:=Color1
     else
     Bitmap.Canvas.FillRect(Rect(x2+i*Pixels_per_RyR, y2+j*Pixels_per_RyR, x2+(i+1)*Pixels_per_RyR, y2+(j+1)*Pixels_per_RyR))
   end;
end;

begin
// color each CRU


// fine structure
//        SizeMax2:=4;   // full voxel of CRU is 4 x 4 RyR. So, one side is always 4 RyR

  FOR CRUi:=0 to nCRUs-1 do
  begin


          intens1_int:= round(255*ArCRU[CRUi].CajSR1/Max_JSR);
          if intens1_int>255 then intens1_int:=255;
          if intens1_int<0 then intens1_int:=0;

   //The value $00FF0000 represents full-intensity pure blue,
    // $0000FF00 is pure green,
    // and $000000FF is pure red.
    // $00000000 (Delphi) is black
    // and $00FFFFFF is white.


        // painting
          // show test CRU
            if Show_test_CRU_boo
//              if fImage.checkBox5.checked
           and (CRUi= CRUi_test) then
//                RGB0:=RGB_white
                color1:=  $00FFFFFF
              else
              // not open but ready to fire
              if (not ArCRU[CRUi].Open) and (ArCRU[CRUi].CajSR1>= CaJSR_spark_activation) then
               begin
              //   RGB0:=RGB_ready;  // paint green
                 color1:=  $0000FF00;
               end
               else
             if  ArCRU[CRUi].Open then
               with RGB0 do   // paint on white shades
                begin
//                    rgbtRed   := intens1_int;
 //                   rgbtGreen := intens1_int;
 //                   rgbtBlue  := intens1_int;
                     color1:=$00010101* intens1_int;
                 end
             else
               with RGB0 do
                  BEGIN // closed in refractory period
//                    rgbtRed   := 0;
//                    rgbtGreen := 0; // intens1_int;
//                    rgbtBlue  := intens1_int;
                     color1:= $00010000*intens1_int; // blue
                END; //

      // coloring voxels

//      if ArCRU[CRUi].fused then  Color1:= $000000FF;
                  //$000000FF; // pureRed
                  // $00FFFFFF; // pure white

       if Show_CRUs_close_to_big_neihgbors then
       if ArCRU[CRUi].labeled then
        begin
         Color1:= $0CC00CC;
        end;

       Bitmap.Canvas.Brush.Color := Color1;



        for voxeli := 0 to ArCRU[CRUi].NVoxels -1 do
      with  ArCRU[CRUi].Voxels[voxeli] do
      begin
        y1:=  yv;
        x1:=  xv;
         y2:=y1*Pixels_per_voxel;
         x2:=x1 *Pixels_per_voxel;

          if Show_CRU_fine_structure then
         begin
             if nRyRv =16 then // voxel full of RyRs
             Bitmap.Canvas.FillRect(Rect(x2, y2, x2+Pixels_per_voxel, y2+Pixels_per_voxel))
            else    // // voxel is partially filled with RyRs
            begin
                N:= nRyRv; // let's color each RyR
//          color1:=  $00FFFFFF;
//          Bitmap.Canvas.Brush.Color := Color1;
                  case Rotationv of
                  // each double loop creates a finer part of the CRU in the last smaller JSR voxel with less than 16 RyRs
                  //  all these RyRs are displayed at same rotation as other larger voxels and shown attached to the CRU
                    1: begin
                         for i := 0 to 3 do
                         for j := 0 to 3  do
                          colorOneRyR;
                       end;

                    2: begin
                         for i := 3 downto 0 do
                         for j := 0 to 3 do
                         colorOneRyR;
                       end;

                    3: begin
                         for i := 0 to 3 do
                         for j := 3 downto 0 do
                         colorOneRyR;
                       end;

                    4: begin
                         for i :=3 downto 0 do
                         for j :=3 downto 0 do
                         colorOneRyR;
                       end;

                   end;  // case rotation

             end
         end //  if Show_CRU_fine_structure
        else // no fine structure
        Bitmap.Canvas.FillRect(Rect(x2, y2, x2+Pixels_per_voxel, y2+Pixels_per_voxel));


       end; // for vixeli


        //Show Ca sensor in white
        //                x,y: integer;    // grid coordinates of the CRU Ca sensor
        if ShowCaSensor then
        begin
          color1:= $0CC00CC; // $00FFFFFF;
          Bitmap.Canvas.Brush.Color := Color1;
          x1:=  ArCRU[CRUi].x_CM;
          y1:=  ArCRU[CRUi].y_CM;
         y2:=y1*Pixels_per_voxel;
         x2:=x1 *Pixels_per_voxel;
         Bitmap.Canvas.FillRect(Rect(x2, y2, x2+Pixels_per_voxel, y2+Pixels_per_voxel))
        end;

    end; // for CRUi

end;  // proc



procedure UpdateBitmap(Voxel:VoxelType;min, max: double;var Bitmap:TBitmap;Ar:Ar2Dtype);
  VAR
  x1,y1, x2,y2  :  INTEGER;
  intens: integer;
  // test,
  Amplitude:double;
  Color1: integer;

begin
with Voxel do
begin
    Amplitude:= max-min;
    if Amplitude=0 then exit; // avoding div to zero
    RGB0.rgbtBlue:=0;
    RGB0.rgbtGreen:=0;


  FOR y1 := 0 TO yGridLen-1 DO
  BEGIN
  y2:=y1*Pixels_per_voxel;
  Row1 := Bitmap.Scanline[y2];

    FOR x1:= 0  TO NvoxX-1 DO
    BEGIN
       if Ar[y1,x1] <= min then intens:=0
       else
       begin
        if fImage.checkbox4.Checked then
        intens:=round(255*(1- exp(-(Ar[y1,x1]-min)/Kd_display_sub)))
         else
          intens:=  round(255*(Ar[y1,x1] -min)/Amplitude);
       if intens>255 then intens:=255;
       if intens<0 then intens:=0;
       end;

//     RGB0.rgbtRed:=intens;
     if fImage.checkbox5.checked  then
     begin
       RGB0:= ColorScheme1(intens, colorSCHi);
      Color1:= $00000001*RGB0.rgbtRed;
      Color1:= Color1+ $00000100*RGB0.rgbtGreen;
      Color1:= Color1+ $00010000*RGB0.rgbtBlue;
     end
        else
       Color1:= intens;

     if Show_test_voxels_xy_cross_lines_boo
//     if fImage.checkBox6.checked
    then // check testing position
     begin
      if (x1 = x_test_sub) or (y1 = y_test_sub) then
      Color1:=  $000000FF; // is pure red.
      //RGB0:=RGB_red
     end;


    x2:=x1 *Pixels_per_voxel;

    //The value $00FF0000 represents full-intensity pure blue,
    // $0000FF00 is pure green,
    // and $000000FF is pure red.
    // $00000000 (Delphi) is black
    // and $00FFFFFF is white.


      Bitmap.Canvas.Brush.Color := Color1;
      //   function Rect(ALeft, ATop, ARight, ABottom: Integer): TRect;


      Bitmap.Canvas.FillRect(Rect(x2, y2,x2+Pixels_per_voxel, y2+Pixels_per_voxel));


{
    for yy:=0 to Pixels_per_voxel -1 do // coloring 1 pixel along y
    begin
    Row1 := Bitmap.Scanline[y2+yy];
     // next line is coloring 1 pixel along x
     for xx:=0  to Pixels_per_voxel -1 do
     begin
      Row1[x2+xx]:=  RGB0;
     end; // for xx
     end; // for yy
 }

    END; // for x
  END;// for y
end; // with voxel
end;





procedure Add1Line;
var xi, yi:integer;
triple1:TRGBTriple;
begin
// if ScanLine_timei = Bitmap_scan1.Width then ScanLine_timei:=0;
   inc(ScanLine_timei);

if ScanLine_along_X_boo then
     begin // along X
          Row1:=   Bitmap1.Scanline[ScanLine_atY* Pixels_per_voxel + Y_offset_paint_JSR_pixels]; // fixed
        for xi:=0 to  Bitmap1.Width-1 do
          begin
           triple1:= Row1[xi]; // varying
           Row2:= Bitmap_scan1.Scanline[xi];
           Row2[ScanLine_timei]:=triple1;
          end; // for x
      end // along X
       else
      begin // along Y
      for yi:= 0 to  Bitmap1.Height-1 do
        begin
          Row1 := Bitmap1.Scanline[yi];  // varying
          triple1:= Row1[ScanLine_atX*Pixels_per_voxel + X_offset_paint_JSR_pixels];// fixed
          Row2:= Bitmap_scan1.Scanline[yi];
          Row2[ScanLine_timei]:=triple1;
         end;// for
       end; // along Y

  // Display on screen
  fScan.Image1.Picture.Graphic := Bitmap_scan1;

  if ScanLine_timei = Bitmap_scan1.Width  then  // the last scanline
  begin
     DoScanLine_boo:= false;
  end;

end;


procedure setup_image_export;
begin
// begin image export
with fImage do
    begin
      ExportName:=Edit13.text;
      ExportRate:=StrToInt(Edit4.Text);
      ExportSamplingi:=ExportRate-1;
    end;
end;



procedure Update_Image;
var s, stime, s1, s2:string;
i, i1:integer;
FnameStr: string;
begin
with fImage do
begin
// show Ca
    UpdateBitmap(VoxelSub, Min_display_sub, Max_display_sub,  Bitmap1, ArSubCyt);

// color CRUs on Image 1
   ColorCRUs(Bitmap1);

// Write Time  and voltage
  if checkbox3.Checked then
  begin
    s1:= FloatToStrF(SimTime,ffGeneral, 8,8);
   if not s1.contains('.') then s1:= s1+'.000';
    i1:= s1.indexOf('.');
    for i := length(s1) to i1+3 do s1:=s1+'0';
    s1:= 'Time(ms)='+s1;//+#9+#9;
    s2:= 'V(mV)='+FloatToStrF(Vm,ffGeneral, 5,5)+'    ';
    s:= s1+'  '+s2 + '    ';
    Bitmap1.Canvas.Brush.Color:= clWhite;//  clBlack;
    Bitmap1.Canvas.TextOut(1, Bitmap1.Height - 30, s);
 end;

// Display on screen
   FImage2.Image1.Picture.Graphic := Bitmap1;

 // Export Image 1
if Export_Images_boo then
begin
  inc(ExportSamplingi);   // count output samples for each image export
  if  ExportSamplingi >= ExportRate then
    begin
     ExportSamplingi:=0;  // zero counter
     stime:= IntToStr(round(SimTime*1000)); //time in us
     // add zeros at front to have 9 digits total and same length file names
     repeat
     stime:= '0'+stime;
     until length(stime)>=9;
     insert('_',stime,4);
     insert('_',stime,8);
     // write to file
     FnameStr:= ExportName+'_'+stime+'.bmp';
     Bitmap1.SaveToFile(ExportDirStr+FnameStr);
     fImage.label11.Caption:= 'Exporting image file: '+ FnameStr;
    end; // if  Exporti
end; // Export_Images_boo

end;// with fImage


// make scan line
if  DoScanLine_boo then
 begin
  // color CRUs on Image 1
   Add1Line;
 end;

end;



procedure TfImage.Button1Click(Sender: TObject);
begin
  FScan.Visible:=true;
  FScan.BringToFront;
end;




Procedure CreateBitMap_for_scanline(var Bitmap:TBitmap; Image:TImage); ///////////////////
 VAR
 Duration_linescan_pixels: integer;

begin

 if TimeTick = 0 then exit;
 Duration_linescan_pixels := StrToInt(fImage.Edit1.Text);

  // width set to duration of scanline
       Image.Width:= Duration_linescan_pixels;

if ScanLine_along_X_boo then
     begin // along X
           Image.Height:=xGridLen*Pixels_per_voxel;
      end
      else
     begin // along Y
           Image.Height:=yGridLen*Pixels_per_voxel;
       end;

Bitmap := TBitmap.Create;
  Bitmap.PixelFormat := pf24bit;
  Bitmap.Width  := Image.Width;
  Bitmap.Height := Image.Height;
end;




procedure TfImage.Button2Click(Sender: TObject);
begin
// begin scan line;
Bitmap_scan1.free;
DoScanLine_boo:= true;
ScanLine_timei:=0;
ScanLine_along_X_boo:= (RadioGroup1.ItemIndex=0);

 ScanLine_atX:= StrToInt(Edit2.Text);
 ScanLine_atY:= StrToInt(Edit3.Text);

if CheckBox8.Checked then
  begin
   ScanLine_atX:= x_test_sub;
   ScanLine_atY:= y_test_sub;
  end;

  CreateBitMap_for_scanline(Bitmap_scan1,fScan.Image1);
end; // proc




procedure Set_image;
var
jSR_Xsize_in_pixels,
//jSR_Ysize_in_pixels,
X_offset_to_CRU_center_pixels, Y_offset_to_CRU_center_pixels: integer;
begin
 if  Bitmap1_have_been_created then Free_Memory_image;
with fImage do
  begin
  Max_JSR:=StrToFloat(edit10.Text);
  Pixels_per_voxel:= StrToInt(Edit6.Text);
  // fine structure will be accurately painted only with Pixels_per_voxel =4  or 8 or 16, etc
  Show_CRU_fine_structure:=   Form1.CheckBox3.Checked and  (Pixels_per_voxel mod 4 =0);
  Pixels_per_RyR:=  Pixels_per_voxel div 4;

  Kd_display_sub:=StrToFloat(Edit9.Text)*(1E-3);
  Max_display_sub:=StrToFloat(Edit7.Text)*(1E-3);
  Min_display_sub:= StrToFloat(Edit8.Text)*(1E-3);
  CreateBitMap(Bitmap1,fIMage2.Image1);

      Bitmap1_have_been_created:=true;

   ShowCaSensor:= CheckBox1.Checked;
  end;// with
end;// proc



procedure TfImage.Button19Click(Sender: TObject);
begin
// begin image export
  setup_image_export;
  Export_Images_boo:=true;
end;

procedure TfImage.Button20Click(Sender: TObject);
begin
// stop image export
  Export_Images_boo:=false;
  fImage.label11.Caption:=  'No image export';
end;

procedure TfImage.Button3Click(Sender: TObject);
begin
Set_image;
if SimTickNumber>0 then Update_Image;
end;

//procedure TfImage.RadioGroup3Click(Sender: TObject);
//begin
// redraw_image2_boo:=true;
//end;

procedure TfImage.FormCreate(Sender: TObject);
begin
  DoScanLine_boo:= false;
  Export_Images_boo:=false;
  Bitmap1_have_been_created:=false;
end;



procedure TfImage.Button5Click(Sender: TObject);
begin
// refresh image
//Set_image;
Update_image;
end;


procedure TfImage.Button7Click(Sender: TObject);
begin
//
fCmap.Visible:= true;
fCmap.BringToFront;
end;

procedure TfImage.Button8Click(Sender: TObject);
begin
 fImage2.Visible:= true;
 fImage2.BringToFront;
end;

procedure TfImage.CheckBox3Click(Sender: TObject);
var s: string;
begin
// on change
if not checkbox3.Checked then
 begin
   // clean text
   s:= '                                                                     ';

    Bitmap1.Canvas.Brush.Color:= clWhite;//  clBlack;
    Bitmap1.Canvas.TextOut(1, Bitmap1.Height - 30, s);


 end;
end;

end.
