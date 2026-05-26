report 50085 "QIX Dep. Entries-incor. Curr."
{
    // QIX01.01.01 01/06/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/DepEntriesincorCurr.rdlc';

    Caption = 'Deposit Entries-incorrect curr';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem("Deposit Entry"; "QIX Deposit Entry")
        {
            DataItemTableView = SORTING("Entry No.");
            RequestFilterFields = "Entry No.";
            column(Deposit_Entry_ID; Deposit_Entry_ID)
            {
            }
            column(Deposit_Entry_ID2; 'DI')
            {
            }
            column(COMPANYNAME; CompanyName)
            {
            }
            column(Deposit_Entry__Customer_No__; "Customer No.")
            {
                IncludeCaption = true;
            }
            column(Deposit_Entry__Entry_No__; "Entry No.")
            {
                IncludeCaption = true;
            }
            column(Deposit_Entry__Posting_Date_; Format("Posting Date"))
            {
            }
            column(Deposit_Entry__Currency_Code_; "Currency Code")
            {
                IncludeCaption = true;
            }
            column(grecCustomer__Currency_Code_; grecCustomer."Currency Code")
            {
            }
            column(Deposit_Entry__Posting_Date_Caption; FieldCaption("Posting Date"))
            {
            }

            trigger OnAfterGetRecord()
            begin
                Deposit_Entry_ID += 1;
                grecCustomer.Get("Deposit Entry"."Customer No.");
                if grecCustomer."Currency Code" = "Deposit Entry"."Currency Code" then
                    CurrReport.Skip;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Deposit_Entry_ID);
                LastFieldNo := FieldNo("Entry No.");
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
        Deposit_EntryCaptionLbl = 'Deposit Entry';
        CurrReport_PAGENOCaptionLbl = 'Page';
        Currency_Code_from_CustomerCaptionLbl = 'Currency Code from Customer';
    }

    var
        LastFieldNo: Integer;
        FooterPrinted: Boolean;
        grecCustomer: Record Customer;
        Deposit_Entry_ID: Integer;
}

