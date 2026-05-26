page 50004 "QIX Dial No Of Copies"
{
    Caption = 'DialNoOfCopies';
    PageType = StandardDialog;

    layout
    {
        area(Content)
        {
            group(Control1000000000)
            {
                field(IntNoOfCopies; IntNoOfCopies)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        IntNoOfCopies: Integer;
        PageText: Text[250];

    procedure GetNoOfCopies(): Integer
    begin
        EXIT(IntNoOfCopies);
    end;

    procedure SetPageText(PageText: Text[250])
    begin
        CurrPage.CAPTION := PageText;
    end;

}