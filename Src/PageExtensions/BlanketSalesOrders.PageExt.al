pageextension 50004 "QIX Blanket Sales Orders" extends "Blanket Sales Orders"
{
    // QIX01.01.17 20160217 CST - add fields: Sell-to Address 1 & 2, Sell-to City, Sell-to County, Blanket Order No., Service Type, Delivery Day, Frequency, Taps, No. of Stations, Access Time, Day No, Call No, Exclude from Route List
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("QIX Sell-to Address"; "Sell-to Address")
            {
                ApplicationArea = All;
            }
            field("QIX Sell-to Address 2"; "Sell-to Address 2")
            {
                ApplicationArea = All;
            }
            field("QIX Sell-to City"; "Sell-to City")
            {
                ApplicationArea = All;
            }
            field("QIX Bill-to County"; "Bill-to County")
            {
                ApplicationArea = All;
            }
        }
        addafter("Currency Code")
        {
            field("QIX Blanket Order No."; "QIX Blanket Order No.")
            {
                ApplicationArea = All;
            }
            field("QIX Service Type"; "QIX Service Type")
            {
                ApplicationArea = All;
            }
            field("QIX Delivery Day"; "QIX Delivery Day")
            {
                ApplicationArea = All;
            }
            field("QIX Frequency"; "QIX Frequency")
            {
                ApplicationArea = All;
            }
            field("QIX Taps"; "QIX Taps")
            {
                ApplicationArea = All;
            }
            field("QIX No. of Stations/Bars"; "QIX No. of Stations/Bars")
            {
                ApplicationArea = All;
            }
            field("QIX Access Time"; "QIX Access Time")
            {
                ApplicationArea = All;
            }
            field("QIX Day No."; "QIX Day No.")
            {
                ApplicationArea = All;
            }
            field("QIX Call No."; "QIX Call No.")
            {
                ApplicationArea = All;
            }
            field("QIX License No."; "QIX License No.")
            {
                ApplicationArea = All;
            }
            field("QIX Exclude from Route List"; "QIX Exclude from Route List")
            {
                ApplicationArea = All;
            }
        }
    }
}

