pageextension 50020 "QIX Payment Journal" extends "Payment Journal"
{
    // AXJST00040 - Payment Journal Export
    //   11/04/04 - Added menu item Excel Dataport to the Function menu on the form
    //   11/19/04 - Added Amount (LCY) and Currency Factor to the form, right after Amount
    layout
    {
        addafter(Amount)
        {
            field("QIX Currency Factor"; "Currency Factor")
            {
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addafter(GenerateEFT)
        {
            separator("QIX Action1000000002")
            {
            }
            action("QIX Excel Dataport")
            {
                Caption = 'Excel Dataport';
                ApplicationArea = All;

                trigger OnAction()
                var
                    lrecJnlLine: Record "Gen. Journal Line";
                    lrptExport: Report "QIX Empty Report";
                begin
                    //<AXJST00040>
                    lrecJnlLine.Reset;
                    lrecJnlLine.SetRange("Journal Template Name", "Journal Template Name");
                    lrecJnlLine.SetRange("Journal Batch Name", "Journal Batch Name");
                    lrptExport.SetTableView(lrecJnlLine);
                    lrptExport.Run;
                    //</AXJST00040>
                end;
            }
        }
    }
}

