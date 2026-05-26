pageextension 50003 "QIX Blanket Sales Order" extends "Blanket Sales Order"
{
    // AXJST00003 - Customer Master
    //   08/31/04 - Added new tab Additional Info to the form
    //            - Added Chain Codes to the Additional Info tab
    // 
    // AXJST00004 - Service Type
    //   08/31/04 - Added Service Type to the Additional Info tab
    // 
    // AXJST00015 - Reason Code
    //   08/31/04 - Added Reason Code to the form
    // 
    // AXJST00020 - Installation Code
    //   09/01/04 - Added new field Installation Code to the Additional Info tab
    // 
    // AXJST00022 - Blanket Sales Order Requirements
    //   09/01/04 - Added new fields Delivery Date, Frequency, Taps, No. of Stations/Bars, Access Time
    // 
    // AXJST00004 - Service Type
    //   11/03/04 - Added External Document No. to the Invoicing tab of the form
    // 
    // AXVBDS0008 - Changes to Blanket Orders
    //   20041105 - Two new controls are added to the Additional Info tab to show the fields Day No. and Call No.
    // 
    // AXMAC00015 - Add License No. to Blanket Sales Order
    //   20041124 - Add field "License No." to Additional Info tab
    // 
    // AXJSTDS00018 - Add field Exclude From Route List to Blanket Order
    //   200412/01 - Added new field Exclude From Route List, boolean
    layout
    {
        addafter(Status)
        {
            field("QIX Reason Code"; "Reason Code")
            {
                ApplicationArea = All;
            }
            field("QIX Exclude from Route List"; "QIX Exclude from Route List")
            {
                ApplicationArea = All;
            }
        }
        addafter("Foreign Trade")
        {
            group("QIX Additional Info")
            {
                Caption = 'Additional Info';
                group("QIX Control1000000015")
                {
                    ShowCaption = false;
                    field("QIX Chain Codes"; "QIX Chain Codes")
                    {
                        Editable = false;
                        ApplicationArea = All;
                    }
                    field("QIX Service Type"; "QIX Service Type")
                    {
                        ApplicationArea = All;
                    }
                    field("QIX Installation Code"; "QIX Installation Code")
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
                    Editable = false;
                    ApplicationArea = All;
                }
            }
        }
    }

}

