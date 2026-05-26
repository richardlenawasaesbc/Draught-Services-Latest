report 50022 "QIX Customer Listing ds"
{
    // QIX01.01.01 25/05/2015 1CF_MBE Upgrade to NAV2015
    DefaultLayout = RDLC;
    RDLCLayout = './Src/Reports/CustomerListingds.rdlc';

    Caption = 'Customer Listing DS';
    PreviewMode = PrintLayout;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = Basic, Suite;

    dataset
    {
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Search Name", "Customer Posting Group", "Currency Code", "Salesperson Code";
            column(Customer_ID; Customer_ID)
            {
            }
            column(Customer_ID2; 'DI')
            {
            }
            column(Customer_Listing_; 'Customer Listing')
            {
            }
            column(TIME; Format(Time, 0, '<Hours12>:<Minutes,2> <AM/PM>'))
            {
            }
            column(CompanyInformation_Name; CompanyInformation.Name)
            {
            }
            column(Customer_TABLECAPTION__________FilterString; Customer.TableCaption + ': ' + FilterString)
            {
            }
            column(Customer__Search_Name_; "Search Name")
            {
                IncludeCaption = true;
            }
            column(Customer_Name; Name)
            {
            }
            column(Customer__Customer_Posting_Group_; "Customer Posting Group")
            {
                IncludeCaption = true;
            }
            column(Customer__Invoice_Disc__Code_; "Invoice Disc. Code")
            {
            }
            column(Customer__Customer_Price_Group_; "Customer Price Group")
            {
                IncludeCaption = true;
            }
            column(PaymentTerms__Due_Date_Calculation_; PaymentTerms."Due Date Calculation")
            {
            }
            column(Customer__Salesperson_Code_; "Salesperson Code")
            {
                IncludeCaption = true;
            }
            column(Customer__Credit_Limit__LCY__; "Credit Limit (LCY)")
            {
                DecimalPlaces = 2 : 2;
                IncludeCaption = true;
            }
            column(Customer_Blocked; Blocked)
            {
                IncludeCaption = true;
            }
            column(Customer__Name_2_; "Name 2")
            {
            }
            column(Customer_Address; Address)
            {
            }
            column(Customer__Customer_Disc__Group_; "Customer Disc. Group")
            {
            }
            column(Customer__Tax_Area_Code_; "Tax Area Code")
            {
                IncludeCaption = true;
            }
            column(Customer__Fin__Charge_Terms_Code_; "Fin. Charge Terms Code")
            {
            }
            column(Customer__Currency_Code_; "Currency Code")
            {
                IncludeCaption = true;
            }
            column(Customer__Balance__LCY__; "Balance (LCY)")
            {
                IncludeCaption = true;
            }
            column(Customer_Comment; Format(Comment))
            {
            }
            column(Customer__Address_2_; "Address 2")
            {
            }
            column(Address3; Address3)
            {
            }
            column(OverLimitMsg; OverLimitMsg)
            {
            }
            column(Customer_Contact; Contact)
            {
            }
            column(Customer__Phone_No__; "Phone No.")
            {
            }
            column(Customer_CommentCaption; FieldCaption(Comment))
            {
            }
            column(PrintAmountsInLocal; PrintAmountsInLocal)
            {
            }
            column(AllHavingBalance; AllHavingBalance)
            {
            }
            column(FilterString; FilterString)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Customer_ID += 1;
                if "Payment Terms Code" <> '' then
                    PaymentTerms.Get("Payment Terms Code")
                else
                    Clear(PaymentTerms);

                CalcFields("Balance (LCY)", Comment);
                if (AllHavingBalance) and ("Balance (LCY)" = 0) then
                    CurrReport.Skip;

                if ("Credit Limit (LCY)" <> 0) and ("Balance (LCY)" > "Credit Limit (LCY)") then
                    OverLimitMsg := '*** Over Limit ***'
                else
                    OverLimitMsg := '';

                if (City <> '') and (County <> '') then
                    Address3 := CopyStr(City + ', ' + County + '  ' + "Post Code", 1, MaxStrLen(Address3))
                else
                    Address3 := CopyStr(DelChr(City + ' ' + County + ' ' + "Post Code", '<>'), 1, MaxStrLen(Address3));
            end;

            trigger OnPreDataItem()
            begin
                Clear(Customer_ID);
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(AllHavingBalance; AllHavingBalance)
                    {
                        Caption = 'Cust. with Balances Only';
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
        CurrReport_PAGENOCaptionLbl = 'Page';
        Amounts_are_in_customer_s_local_currency_CaptionLbl = 'Amounts are in customer''''s local currency.';
        All_amounts_are_in_US_Dollars_CaptionLbl = 'All amounts are in US Dollars.';
        Customers_without_balances_are_not_listed_CaptionLbl = 'Customers without balances are not listed.';
        Name_and_AddressCaptionLbl = 'Name and Address';
        Customer__Invoice_Disc__Code_CaptionLbl = 'Discounts';
        PaymentTerms__Due_Date_Calculation_CaptionLbl = 'Terms';
        Contact_and_Phone_NumberCaptionLbl = 'Contact and Phone Number';
        Customer__Fin__Charge_Terms_Code_CaptionLbl = 'Fin Chrg';
        Customer__Customer_Disc__Group_CaptionLbl = 'Inv. / Item';
    }

    trigger OnPreReport()
    begin
        CompanyInformation.Get('');
        FilterString := Customer.GetFilters;
        PrintAmountsInLocal := false;  // until FlowFields work for this
    end;

    var
        PrintAmountsInLocal: Boolean;
        AllHavingBalance: Boolean;
        FilterString: Text[250];
        OverLimitMsg: Text[18];
        Address3: Text[80];
        PaymentTerms: Record "Payment Terms";
        CompanyInformation: Record "Company Information";
        Customer_ID: Integer;
}

