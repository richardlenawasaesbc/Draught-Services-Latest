report 50097 "QIX Closed Dep. without det."
{
    // QIX01.01.20 20170111 MST - New report
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/ClosedDepwithoutdet.rdlc';

    Caption = 'Closed Deposit without details';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem("QIX Deposit Entry"; "QIX Deposit Entry")
        {
            RequestFilterFields = "Customer No.", "Posting Date", "Entry No.";
            column(DepositEntryNo; "QIX Deposit Entry"."Entry No.")
            {
            }
            column(PostingDate; "QIX Deposit Entry"."Posting Date")
            {
            }
            column(CustomerNo; "QIX Deposit Entry"."Customer No.")
            {
            }
            column(Amount; "QIX Deposit Entry".Amount)
            {
            }

            trigger OnAfterGetRecord()
            begin
                DepositDetails.Reset;
                if not Closed then CurrReport.Skip;

                DepositDetails.SetFilter(DepositDetails."Deposit Entry No.", '%1', "Entry No.");
                if DepositDetails.FindSet() then
                    CurrReport.Skip
                else
                    if UpdateRec then begin
                        Validate("Remaining Amount", Amount);
                        Validate(Closed, false);
                        Modify;
                    end;
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field(UpdateRec; UpdateRec)
                {
                    Caption = 'Update Closed field';
                    ApplicationArea = All;
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    trigger OnInitReport()
    begin
        UpdateRec := false;
    end;

    trigger OnPreReport()
    begin
        if "QIX Deposit Entry".Count <> 1 then Error('Please filter the report to run on a single deposit entry.');
    end;

    var
        DepositDetails: Record "QIX Deposit Detail Entry";
        UpdateRec: Boolean;
}

