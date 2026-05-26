report 50066 "QIX Customer Balances"
{
    // QIX01.01.01 29/05/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/CustomerBalances.rdlc';

    Caption = 'Customer Balances';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = SORTING("Search Name");
            column(Customer_ID; Customer_ID)
            {
            }
            column(Customer_ID2; 'DI')
            {
            }
            column(COMPANYNAME; CompanyName)
            {
            }
            column(Customer__Search_Name_; "Search Name")
            {
                IncludeCaption = true;
            }
            column(Customer__No__; "No.")
            {
                IncludeCaption = true;
            }
            column(Customer_Name; Name)
            {
                IncludeCaption = true;
            }
            column(Customer__Balance__LCY__; "Balance (LCY)")
            {
                IncludeCaption = true;
            }
            column(Customer__Balance_Due__LCY__; "Balance Due (LCY)")
            {
                IncludeCaption = true;
            }
            column(Balance__LCY______Balance_Due__LCY__; "Balance (LCY)" - "Balance Due (LCY)")
            {
            }

            trigger OnAfterGetRecord()
            begin
                Customer_ID += 1;
            end;

            trigger OnPreDataItem()
            begin
                Clear(Customer_ID);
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
        CustomerCaptionLbl = 'Customer';
        CurrReport_PAGENOCaptionLbl = 'Page';
        DifferenceCaptionLbl = 'Difference';
    }

    var
        Customer_ID: Integer;
}

