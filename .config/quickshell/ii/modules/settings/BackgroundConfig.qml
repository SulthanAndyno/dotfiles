import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ContentPage {
    forceWidth: true

    ContentSection {
        icon: "sync_alt"
        title: Translation.tr("Parallax")

        ConfigSwitch {
            buttonIcon: "unfold_more_double"
            text: Translation.tr("Vertical")
            checked: Config.options.background.parallax.vertical
            onCheckedChanged: {
                Config.options.background.parallax.vertical = checked;
            }
        }

        ConfigRow {
            uniform: true
            ConfigSwitch {
                buttonIcon: "counter_1"
                text: Translation.tr("Depends on workspace")
                checked: Config.options.background.parallax.enableWorkspace
                onCheckedChanged: {
                    Config.options.background.parallax.enableWorkspace = checked;
                }
            }
            ConfigSwitch {
                buttonIcon: "side_navigation"
                text: Translation.tr("Depends on sidebars")
                checked: Config.options.background.parallax.enableSidebar
                onCheckedChanged: {
                    Config.options.background.parallax.enableSidebar = checked;
                }
            }
        }
        ConfigSwitch {
            buttonIcon: "widgets"
            text: Translation.tr("Move widgets with parallax")
            checked: (Config.options.background.parallax.widgetsFactor ?? 0) > 0
            onCheckedChanged: {
                Config.options.background.parallax.widgetsFactor = checked ? 1.2 : 0;
            }
        }
        ConfigSpinBox {
            icon: "loupe"
            text: Translation.tr("Preferred wallpaper zoom (%)")
            value: Config.options.background.parallax.workspaceZoom * 100
            from: 10
            to: 200
            stepSize: 1
            onValueChanged: {
                Config.options.background.parallax.workspaceZoom = value / 100;
            }
        }
    }

    ContentSection {
        icon: "widgets"
        title: Translation.tr("Desktop Widgets")

        ConfigSwitch {
            buttonIcon: Config.options.background.widgets.lockAll ? "lock" : "lock_open"
            text: Translation.tr("Lock all widget positions")
            checked: Config.options.background.widgets.lockAll
            onCheckedChanged: {
                Config.options.background.widgets.lockAll = checked;
            }
        }
    }

    ContentSection {
        id: settingsClock
        icon: "clock_loader_40"
        title: Translation.tr("Widget: Clock")

        function stylePresent(styleName) {
            if (!Config.options.background.widgets.clock.showOnlyWhenLocked && Config.options.background.widgets.clock.style === styleName) {
                return true;
            }
            if (Config.options.background.widgets.clock.styleLocked === styleName) {
                return true;
            }
            return false;
        }

        readonly property bool digitalPresent: stylePresent("digital")
        readonly property bool cookiePresent: stylePresent("cookie")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.clock
        }

        ConfigSwitch {
            buttonIcon: "lock_clock"
            text: Translation.tr("Show only when locked")
            checked: Config.options.background.widgets.clock.showOnlyWhenLocked
            onCheckedChanged: {
                Config.options.background.widgets.clock.showOnlyWhenLocked = checked;
            }
        }

        ConfigRow {
            ContentSubsection {
                visible: !Config.options.background.widgets.clock.showOnlyWhenLocked
                title: Translation.tr("Clock style")
                Layout.fillWidth: true
                ConfigSelectionArray {
                    currentValue: Config.options.background.widgets.clock.style
                    onSelected: newValue => {
                        Config.options.background.widgets.clock.style = newValue;
                    }
                    options: [
                        {
                            displayName: Translation.tr("Digital"),
                            icon: "timer_10",
                            value: "digital"
                        },
                        {
                            displayName: Translation.tr("Cookie"),
                            icon: "cookie",
                            value: "cookie"
                        }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Clock style (locked)")
                Layout.fillWidth: false
                ConfigSelectionArray {
                    currentValue: Config.options.background.widgets.clock.styleLocked
                    onSelected: newValue => {
                        Config.options.background.widgets.clock.styleLocked = newValue;
                    }
                    options: [
                        {
                            displayName: Translation.tr("Digital"),
                            icon: "timer_10",
                            value: "digital"
                        },
                        {
                            displayName: Translation.tr("Cookie"),
                            icon: "cookie",
                            value: "cookie"
                        }
                    ]
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.digitalPresent
            title: Translation.tr("Digital clock settings")
            tooltip: Translation.tr("Font width and roundness settings are only available for some fonts like Google Sans Flex")

            ConfigRow {
                uniform: true
                ConfigSwitch {
                    buttonIcon: "vertical_distribute"
                    text: Translation.tr("Vertical")
                    checked: Config.options.background.widgets.clock.digital.vertical
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.vertical = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "animation"
                    text: Translation.tr("Animate time change")
                    checked: Config.options.background.widgets.clock.digital.animateChange
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.animateChange = checked;
                    }
                }
            }

            ConfigRow {
                uniform: true

                ConfigSwitch {
                    buttonIcon: "date_range"
                    text: Translation.tr("Show date")
                    checked: Config.options.background.widgets.clock.digital.showDate
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.showDate = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "activity_zone"
                    text: Translation.tr("Use adaptive alignment")
                    checked: Config.options.background.widgets.clock.digital.adaptiveAlignment
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.adaptiveAlignment = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Aligns the date and quote to left, center or right depending on its position on the screen.")
                    }
                }
            }

            MaterialTextArea {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Font family")
                text: Config.options.background.widgets.clock.digital.font.family
                wrapMode: TextEdit.Wrap
                onTextChanged: {
                    Config.options.background.widgets.clock.digital.font.family = text;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font weight")
                value: Config.options.background.widgets.clock.digital.font.weight
                usePercentTooltip: false
                buttonIcon: "format_bold"
                from: 1
                to: 1000
                stopIndicatorValues: [350]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.weight = value;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font size")
                value: Config.options.background.widgets.clock.digital.font.size
                usePercentTooltip: false
                buttonIcon: "format_size"
                from: 50
                to: 700
                stopIndicatorValues: [90]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.size = value;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font width")
                value: Config.options.background.widgets.clock.digital.font.width
                usePercentTooltip: false
                buttonIcon: "fit_width"
                from: 25
                to: 125
                stopIndicatorValues: [100]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.width = value;
                }
            }
            ConfigSlider {
                text: Translation.tr("Font roundness")
                value: Config.options.background.widgets.clock.digital.font.roundness
                usePercentTooltip: false
                buttonIcon: "line_curve"
                from: 0
                to: 100
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.roundness = value;
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Cookie clock settings")

            ConfigSwitch {
                buttonIcon: "wand_stars"
                text: Translation.tr("Auto styling with Gemini")
                checked: Config.options.background.widgets.clock.cookie.aiStyling
                onCheckedChanged: {
                    Config.options.background.widgets.clock.cookie.aiStyling = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Uses Gemini to categorize the wallpaper then picks a preset based on it.\nYou'll need to set Gemini API key on the left sidebar first.\nImages are downscaled for performance, but just to be safe,\ndo not select wallpapers with sensitive information.")
                }
            }

            ConfigSwitch {
                buttonIcon: "airwave"
                text: Translation.tr("Use old sine wave cookie implementation")
                checked: Config.options.background.widgets.clock.cookie.useSineCookie
                onCheckedChanged: {
                    Config.options.background.widgets.clock.cookie.useSineCookie = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Looks a bit softer and more consistent with different number of sides,\nbut has less impressive morphing")
                }
            }

            ConfigSpinBox {
                icon: "add_triangle"
                text: Translation.tr("Sides")
                value: Config.options.background.widgets.clock.cookie.sides
                from: 0
                to: 40
                stepSize: 1
                onValueChanged: {
                    Config.options.background.widgets.clock.cookie.sides = value;
                }
            }

            ConfigSwitch {
                buttonIcon: "autoplay"
                text: Translation.tr("Constantly rotate")
                checked: Config.options.background.widgets.clock.cookie.constantlyRotate
                onCheckedChanged: {
                    Config.options.background.widgets.clock.cookie.constantlyRotate = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Makes the clock always rotate. This is extremely expensive\n(expect 50% usage on Intel UHD Graphics) and thus impractical.")
                }
            }

            ConfigRow {

                ConfigSwitch {
                    enabled: Config.options.background.widgets.clock.cookie.dialNumberStyle === "dots" || Config.options.background.widgets.clock.cookie.dialNumberStyle === "full"
                    buttonIcon: "brightness_7"
                    text: Translation.tr("Hour marks")
                    checked: Config.options.background.widgets.clock.cookie.hourMarks
                    onEnabledChanged: {
                        checked = Config.options.background.widgets.clock.cookie.hourMarks;
                    }
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.cookie.hourMarks = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Can only be turned on using the 'Dots' or 'Full' dial style for aesthetic reasons")
                    }
                }

                ConfigSwitch {
                    enabled: Config.options.background.widgets.clock.cookie.dialNumberStyle !== "numbers"
                    buttonIcon: "timer_10"
                    text: Translation.tr("Digits in the middle")
                    checked: Config.options.background.widgets.clock.cookie.timeIndicators
                    onEnabledChanged: {
                        checked = Config.options.background.widgets.clock.cookie.timeIndicators;
                    }
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.cookie.timeIndicators = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Can't be turned on when using 'Numbers' dial style for aesthetic reasons")
                    }
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Dial style")
            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.dialNumberStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.dialNumberStyle = newValue;
                    if (newValue !== "dots" && newValue !== "full") {
                        Config.options.background.widgets.clock.cookie.hourMarks = false;
                    }
                    if (newValue === "numbers") {
                        Config.options.background.widgets.clock.cookie.timeIndicators = false;
                    }
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "none"
                    },
                    {
                        displayName: Translation.tr("Dots"),
                        icon: "graph_6",
                        value: "dots"
                    },
                    {
                        displayName: Translation.tr("Full"),
                        icon: "history_toggle_off",
                        value: "full"
                    },
                    {
                        displayName: Translation.tr("Numbers"),
                        icon: "counter_1",
                        value: "numbers"
                    }
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Hour hand")
            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.hourHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.hourHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Hollow"),
                        icon: "circle",
                        value: "hollow"
                    },
                    {
                        displayName: Translation.tr("Fill"),
                        icon: "eraser_size_5",
                        value: "fill"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Minute hand")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.minuteHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.minuteHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Thin"),
                        icon: "line_end",
                        value: "thin"
                    },
                    {
                        displayName: Translation.tr("Medium"),
                        icon: "eraser_size_2",
                        value: "medium"
                    },
                    {
                        displayName: Translation.tr("Bold"),
                        icon: "eraser_size_4",
                        value: "bold"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Second hand")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.secondHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.secondHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Line"),
                        icon: "line_end",
                        value: "line"
                    },
                    {
                        displayName: Translation.tr("Dot"),
                        icon: "adjust",
                        value: "dot"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Date style")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.dateStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.dateStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Bubble"),
                        icon: "bubble_chart",
                        value: "bubble"
                    },
                    {
                        displayName: Translation.tr("Border"),
                        icon: "rotate_right",
                        value: "border"
                    },
                    {
                        displayName: Translation.tr("Rect"),
                        icon: "rectangle",
                        value: "rect"
                    }
                ]
            }
        }

        ContentSubsection {
            title: Translation.tr("Quote")

            ConfigSwitch {
                buttonIcon: "check"
                text: Translation.tr("Enable")
                checked: Config.options.background.widgets.clock.quote.enable
                onCheckedChanged: {
                    Config.options.background.widgets.clock.quote.enable = checked;
                }
            }
            MaterialTextArea {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Quote")
                text: Config.options.background.widgets.clock.quote.text
                wrapMode: TextEdit.Wrap
                onTextChanged: {
                    Config.options.background.widgets.clock.quote.text = text;
                }
            }
        }
    }

    ContentSection {
        icon: "weather_mix"
        title: Translation.tr("Widget: Weather")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.weather
        }
    }

    ContentSection {
        icon: "waving_hand"
        title: Translation.tr("Widget: Greeting & Status")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.greeting
        }

        ConfigSwitch {
            buttonIcon: "monitoring"
            text: Translation.tr("Show uptime & power chips")
            checked: Config.options.background.widgets.greeting.showStatusChips
            onCheckedChanged: {
                Config.options.background.widgets.greeting.showStatusChips = checked;
            }
        }

        MaterialTextArea {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Display name")
            text: Config.options.background.widgets.greeting.userName
            onTextChanged: {
                Config.options.background.widgets.greeting.userName = text;
            }
        }

        MaterialTextArea {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Subtitle tagline")
            text: Config.options.background.widgets.greeting.subtitle
            onTextChanged: {
                Config.options.background.widgets.greeting.subtitle = text;
            }
        }
    }

    ContentSection {
        icon: "checklist"
        title: Translation.tr("Widget: Todo Note")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.todo
        }

        ConfigSwitch {
            buttonIcon: "done_all"
            text: Translation.tr("Show completed tasks")
            checked: Config.options.background.widgets.todo.showCompleted
            onCheckedChanged: {
                Config.options.background.widgets.todo.showCompleted = checked;
            }
        }

        ConfigSpinBox {
            icon: "format_list_numbered"
            text: Translation.tr("Max visible tasks")
            value: Config.options.background.widgets.todo.maxItems
            from: 1
            to: 12
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.todo.maxItems = value;
            }
        }

        MaterialTextArea {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Header title")
            text: Config.options.background.widgets.todo.title
            onTextChanged: {
                Config.options.background.widgets.todo.title = text;
            }
        }
    }

    ContentSection {
        icon: "photo_frame"
        title: Translation.tr("Widget: Photo Frame")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.photo
        }

        ContentSubsection {
            title: Translation.tr("Frame style")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.photo.style
                onSelected: newValue => {
                    Config.options.background.widgets.photo.style = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("Polaroid"),
                        icon: "crop_portrait",
                        value: "polaroid"
                    },
                    {
                        displayName: Translation.tr("Rounded"),
                        icon: "rounded_corner",
                        value: "rounded"
                    }
                ]
            }
        }

        ConfigSpinBox {
            icon: "photo_size_select_large"
            text: Translation.tr("Frame size (px)")
            value: Config.options.background.widgets.photo.size
            from: 140
            to: 360
            stepSize: 10
            onValueChanged: {
                Config.options.background.widgets.photo.size = value;
            }
        }

        ConfigSpinBox {
            icon: "screen_rotation_alt"
            text: Translation.tr("Polaroid tilt (deg)")
            value: Config.options.background.widgets.photo.tilt
            from: -10
            to: 10
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.photo.tilt = value;
            }
        }

        MaterialTextField {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Image path")
            text: Config.options.background.widgets.photo.imagePath
            onEditingFinished: {
                Config.options.background.widgets.photo.imagePath = text;
            }
        }

        ConfigRow {
            uniform: true

            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "folder_open"
                mainText: Translation.tr("Choose image")
                onClicked: photoSettingsPicker.pick("--pick")
            }

            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "shuffle"
                mainText: Translation.tr("Random image")
                onClicked: photoSettingsPicker.pick("--random")
            }
        }

        Process {
            id: photoSettingsPicker
            function pick(modeFlag) {
                if (running) return;
                const scriptPath = FileUtils.trimFileProtocol(`${Directories.scriptPath}/images/pick-image.py`);
                command = ["python3", scriptPath, modeFlag, Config.options.background.widgets.photo.imagePath ?? ""];
                running = true;
            }
            stdout: StdioCollector {
                id: settingsPickerCollector
                onStreamFinished: {
                    const chosen = settingsPickerCollector.text.trim();
                    if (chosen.length > 0) {
                        Config.options.background.widgets.photo.imagePath = chosen;
                    }
                }
            }
        }

        MaterialTextArea {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Short caption")
            text: Config.options.background.widgets.photo.caption
            onTextChanged: {
                Config.options.background.widgets.photo.caption = text;
            }
        }
    }

    ContentSection {
        icon: "music_note"
        title: Translation.tr("Widget: Now Playing")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.music
        }

        ConfigSwitch {
            buttonIcon: "visibility_off"
            text: Translation.tr("Hide automatically when no media is open")
            checked: Config.options.background.widgets.music.hideWhenIdle
            onCheckedChanged: {
                Config.options.background.widgets.music.hideWhenIdle = checked;
            }
        }
    }

    ContentSection {
        icon: "lan"
        title: Translation.tr("Widget: Dev Servers")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.devServer
        }

        ConfigSwitch {
            buttonIcon: "visibility_off"
            text: Translation.tr("Hide automatically when no dev servers are listening")
            checked: Config.options.background.widgets.devServer.hideWhenIdle
            onCheckedChanged: {
                Config.options.background.widgets.devServer.hideWhenIdle = checked;
            }
        }

        ConfigSwitch {
            buttonIcon: "filter_list"
            text: Translation.tr("Include system ports (hidden PID)")
            checked: Config.options.background.widgets.devServer.showSystemPorts
            onCheckedChanged: {
                Config.options.background.widgets.devServer.showSystemPorts = checked;
            }
        }

        ConfigSpinBox {
            icon: "format_list_numbered"
            text: Translation.tr("Max visible ports")
            value: Config.options.background.widgets.devServer.maxItems
            from: 1
            to: 10
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.devServer.maxItems = value;
            }
        }
    }

    ContentSection {
        icon: "calendar_month"
        title: Translation.tr("Widget: Calendar & Deadlines")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.calendar
        }

        ConfigRow {
            uniform: true

            ConfigSwitch {
                buttonIcon: "date_range"
                text: Translation.tr("Start week on Monday")
                checked: Config.options.background.widgets.calendar.startMonday
                onCheckedChanged: {
                    Config.options.background.widgets.calendar.startMonday = checked;
                }
            }

            ConfigSwitch {
                buttonIcon: "event_upcoming"
                text: Translation.tr("Show deadline countdowns")
                checked: Config.options.background.widgets.calendar.showDeadlines
                onCheckedChanged: {
                    Config.options.background.widgets.calendar.showDeadlines = checked;
                }
            }
        }

        ConfigSpinBox {
            icon: "format_list_numbered"
            text: Translation.tr("Max visible deadlines")
            value: Config.options.background.widgets.calendar.maxDeadlines
            from: 1
            to: 8
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.calendar.maxDeadlines = value;
            }
        }

        ConfigRow {
            uniform: true

            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "add_task"
                mainText: Translation.tr("Add deadline")
                onClicked: calendarAddProc.open()
            }

            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "event_busy"
                mainText: Translation.tr("Clear past")
                onClicked: {
                    const now = new Date();
                    const todayMidnight = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
                    const current = Config.options.background.widgets.calendar.deadlines ?? [];
                    Config.options.background.widgets.calendar.deadlines = current.filter(item => {
                        if (!item || !item.date) return false;
                        const p = String(item.date).split("-");
                        if (p.length !== 3) return false;
                        const dt = new Date(parseInt(p[0], 10), parseInt(p[1], 10) - 1, parseInt(p[2], 10)).getTime();
                        return !isNaN(dt) && dt >= todayMidnight;
                    });
                }
            }
        }

        Process {
            id: calendarAddProc
            function open() {
                if (running) return;
                const scriptPath = FileUtils.trimFileProtocol(`${Directories.scriptPath}/calendar/add-deadline.py`);
                command = ["python3", scriptPath];
                running = true;
            }
            stdout: StdioCollector {
                id: calendarAddCollector
                onStreamFinished: {
                    const raw = calendarAddCollector.text.trim();
                    if (raw.length === 0) return;
                    try {
                        const entry = JSON.parse(raw);
                        if (entry.title && entry.date) {
                            const current = Config.options.background.widgets.calendar.deadlines ?? [];
                            Config.options.background.widgets.calendar.deadlines = [...current, { title: entry.title, date: entry.date }];
                        }
                    } catch (e) {}
                }
            }
        }
    }

    ContentSection {
        icon: "commit"
        title: Translation.tr("Widget: Git Pulse")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.gitPulse
        }

        ConfigRow {
            uniform: true
            ConfigSwitch {
                buttonIcon: "filter_alt"
                text: Translation.tr("Show clean repos")
                checked: Config.options.background.widgets.gitPulse.showClean
                onCheckedChanged: {
                    Config.options.background.widgets.gitPulse.showClean = checked;
                }
            }
            ConfigSwitch {
                buttonIcon: "visibility_off"
                text: Translation.tr("Hide when all clean")
                checked: Config.options.background.widgets.gitPulse.hideWhenClean
                onCheckedChanged: {
                    Config.options.background.widgets.gitPulse.hideWhenClean = checked;
                }
            }
        }

        ConfigSpinBox {
            icon: "format_list_numbered"
            text: Translation.tr("Max visible repositories")
            value: Config.options.background.widgets.gitPulse.maxItems
            from: 1
            to: 12
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.gitPulse.maxItems = value;
            }
        }
    }

    ContentSection {
        icon: "deployed_code"
        title: Translation.tr("Widget: Docker Containers")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.docker
        }

        ConfigSwitch {
            buttonIcon: "visibility_off"
            text: Translation.tr("Hide when daemon is stopped")
            checked: Config.options.background.widgets.docker.hideWhenOff
            onCheckedChanged: {
                Config.options.background.widgets.docker.hideWhenOff = checked;
            }
        }

        ConfigSpinBox {
            icon: "format_list_numbered"
            text: Translation.tr("Max visible containers")
            value: Config.options.background.widgets.docker.maxItems
            from: 1
            to: 12
            stepSize: 1
            onValueChanged: {
                Config.options.background.widgets.docker.maxItems = value;
            }
        }
    }

    ContentSection {
        icon: "local_fire_department"
        title: Translation.tr("Widget: GitHub Contributions")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.githubStreak
        }

        ConfigSwitch {
            buttonIcon: "palette"
            text: Translation.tr("Classic GitHub green palette")
            checked: Config.options.background.widgets.githubStreak.useGithubGreen
            onCheckedChanged: {
                Config.options.background.widgets.githubStreak.useGithubGreen = checked;
            }
        }

        ConfigSpinBox {
            icon: "date_range"
            text: Translation.tr("Weeks displayed")
            value: Config.options.background.widgets.githubStreak.weeksShown
            from: 8
            to: 36
            stepSize: 2
            onValueChanged: {
                Config.options.background.widgets.githubStreak.weeksShown = value;
            }
        }

        MaterialTextArea {
            Layout.fillWidth: true
            placeholderText: Translation.tr("GitHub username")
            text: Config.options.background.widgets.githubStreak.username
            onTextChanged: {
                Config.options.background.widgets.githubStreak.username = text.trim();
            }
        }
    }

    ContentSection {
        icon: "monitor_heart"
        title: Translation.tr("Widget: Arch Health")

        WidgetPlacementRow {
            widgetConfig: Config.options.background.widgets.sysHealth
        }
    }

    component WidgetPlacementRow: ColumnLayout {
        id: placementRow
        required property var widgetConfig
        Layout.fillWidth: true
        spacing: 4

        ConfigRow {
            Layout.fillWidth: true

            ConfigSwitch {
                Layout.fillWidth: false
                buttonIcon: "check"
                text: Translation.tr("Enable")
                checked: placementRow.widgetConfig.enable
                onCheckedChanged: {
                    placementRow.widgetConfig.enable = checked;
                }
            }
            Item {
                Layout.fillWidth: true
            }
            ConfigSelectionArray {
                Layout.fillWidth: false
                currentValue: placementRow.widgetConfig.placementStrategy
                onSelected: newValue => {
                    placementRow.widgetConfig.placementStrategy = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("Draggable"),
                        icon: "drag_pan",
                        value: "free"
                    },
                    {
                        displayName: Translation.tr("Least busy"),
                        icon: "category",
                        value: "leastBusy"
                    },
                    {
                        displayName: Translation.tr("Most busy"),
                        icon: "shapes",
                        value: "mostBusy"
                    },
                ]
            }
        }

        ConfigSwitch {
            buttonIcon: (placementRow.widgetConfig.locked || Config.options.background.widgets.lockAll) ? "lock" : "lock_open"
            text: Config.options.background.widgets.lockAll
                ? Translation.tr("Lock position (global lock active)")
                : Translation.tr("Lock position")
            checked: placementRow.widgetConfig.locked
            onCheckedChanged: {
                placementRow.widgetConfig.locked = checked;
            }
        }
    }
}
