param([Parameter(Mandatory)][string]$ManifestPath)

$ErrorActionPreference = 'Stop'
[xml]$manifest = Get-Content -LiteralPath $ManifestPath -Raw
$ns = [System.Xml.XmlNamespaceManager]::new($manifest.NameTable)
$ns.AddNamespace('a', 'http://schemas.android.com/apk/res/android')

$required = @{
    '/manifest[@package="io.github.lucasmcoleman.absorbautomotive"]' = 'Automotive application identity'
    '/manifest/uses-feature[@a:name="android.hardware.type.automotive" and @a:required="true"]' = 'Required automotive hardware'
    '/manifest/application[@a:appCategory="audio"]/meta-data[@a:name="com.android.automotive" and @a:resource="@xml/automotive_app_desc"]' = 'Native automotive media discovery'
    '/manifest/application/service[@a:name="com.ryanheise.audioservice.AudioService" and @a:exported="true" and @a:foregroundServiceType="mediaPlayback"]/intent-filter/action[@a:name="android.media.browse.MediaBrowserService"]' = 'Exported media browser'
    '/manifest/application[@a:icon="@drawable/ic_roadshelf"]' = 'RoadShelf app icon'
    '/manifest/application/activity[@a:name="com.barnabas.absorb.MainActivity" and @a:exported="true"]/intent-filter[action[@a:name="android.intent.action.APPLICATION_PREFERENCES"] and category[@a:name="android.intent.category.DEFAULT"]]' = 'Parked setup entry'
}
$forbidden = @{
    '/manifest/uses-permission[@a:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC"]' = 'Foreground data sync permission'
    '/manifest/application/service[contains(concat("|", @a:foregroundServiceType, "|"), "|dataSync|")]' = 'Foreground data sync service type'
    '/manifest/application/service[@a:name="com.dexterous.flutterlocalnotifications.ForegroundService" or @a:name="com.bbflight.background_downloader.UIDTJobService"]' = 'Download or local-notification foreground service'
    '/manifest/application/receiver[@a:name="com.bbflight.background_downloader.NotificationReceiver"]' = 'Download notification resume receiver'
    '/manifest/application//action[@a:name="android.intent.action.MAIN" or @a:name="android.appwidget.action.APPWIDGET_UPDATE"]' = 'Launcher or home-screen widget'
    '/manifest/application//category[@a:name="android.intent.category.LAUNCHER" or @a:name="android.intent.category.LEANBACK_LAUNCHER"]' = 'Launcher category'
    '/manifest/application//meta-data[@a:name="distractionOptimized" and @a:value="true"]' = 'Driving access to setup'
    '/manifest/application/meta-data[starts-with(@a:name,"com.google.android.gms.car.") or starts-with(@a:name,"com.google.android.gms.cast.")]' = 'Projection or Cast metadata'
    '/manifest/application/service[contains(@a:name,"Wear") or contains(@a:name,"Cast") or contains(@a:name,"ReconnectionService")]' = 'Wear or Cast service'
    '/manifest/application/receiver[starts-with(@a:name,"com.google.android.gms.cast.")]' = 'Cast receiver'
    '/manifest/uses-permission[@a:name="android.permission.REQUEST_INSTALL_PACKAGES"]' = 'APK installer permission'
    '/manifest/uses-permission[@a:name="android.permission.READ_EXTERNAL_STORAGE" or @a:name="android.permission.WRITE_EXTERNAL_STORAGE" or @a:name="android.permission.READ_MEDIA_IMAGES" or @a:name="android.permission.READ_MEDIA_VIDEO"]' = 'Shared storage or visual-media permission'
    '/manifest/application//data[@a:scheme="absorb" or @a:scheme="bookorbit"]' = 'Upstream URI scheme'
}

$problems = @(
    foreach ($path in $required.Keys) {
        if (-not $manifest.SelectSingleNode($path, $ns)) { "Missing $($required[$path])" }
    }
    foreach ($path in $forbidden.Keys) {
        if ($manifest.SelectSingleNode($path, $ns)) { "Unexpected $($forbidden[$path])" }
    }
)
if ($problems.Count) { throw ($problems -join [Environment]::NewLine) }
'Automotive merged manifest assertions passed.'
