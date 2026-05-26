pageextension 50022 "QIX Posted Deposit" extends "Posted Deposit"
{
    // QIX01.01.11 20151214 CST - modify the print button to print report "Deposit - DS" instead of standard report
    actions
    {
        addafter(Print)
        {
            action("QIX PrintDS")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Print';
                Ellipsis = true;
                Image = Print;
                Promoted = true;
                PromotedCategory = Category5;
                ToolTip = 'Prepare to print the document. A report request window for the document opens where you can specify what to include on the print-out.';

                trigger OnAction()
                var
                    PostedDepositHeader: Record "Posted Deposit Header";
                begin
                    PostedDepositHeader.SetRange("No.", "No.");
                    //REPORT.RUN(REPORT::Deposit,TRUE,FALSE,PostedDepositHeader);
                    REPORT.Run(REPORT::"QIX Deposit - DS", true, false, PostedDepositHeader);
                end;
            }
        }

        modify(Print)
        {
            Enabled = false;
            Visible = false;
        }

    }
}

