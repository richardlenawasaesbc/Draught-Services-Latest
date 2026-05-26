report 70015 "QIX Customer Search Desc."
{
    // QIX01.01.01 02/06/15 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/CustomerSearchDesc.rdlc';

    Caption = 'Customer Search Description';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Customer; Customer)
        {
            DataItemTableView = SORTING("Search Name") WHERE("Search Name" = FILTER(<> ''));
            column(Customer_ID; Customer_ID)
            {
            }
            column(Customer_ID2; 'DI')
            {
            }
            column(COMPANYNAME; CompanyName)
            {
            }
            column(Customer__No__; "No.")
            {
                IncludeCaption = true;
            }
            column(Customer__Search_Name_; "Search Name")
            {
                IncludeCaption = true;
            }
            column(gtxtError; gtxtError)
            {
            }
            column(Customer_Name; Name)
            {
                IncludeCaption = true;
            }

            trigger OnAfterGetRecord()
            begin
                Customer_ID += 1;
                gtxtError := '';
                if StrLen("Search Name") > 8 then begin
                    gtxtError := 'Search Name too long';
                end;

                if "Search Name" = gcdePreviousSearchName then begin
                    if gtxtError = '' then
                        gtxtError := 'Search Name is Duplicated'
                    else
                        gtxtError := gtxtError + '; Search Name is Duplicated';
                end;

                gcdePreviousSearchName := "Search Name";
            end;

            trigger OnPreDataItem()
            begin
                Clear(Customer_ID);
                gcdePreviousSearchName := 'XXXXXXXXXXXXXXXXX';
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
        gtxtErrorCaptionLbl = 'Error';
    }

    var
        gtxtError: Text[240];
        gcdePreviousSearchName: Code[100];
        Customer_ID: Integer;
}

