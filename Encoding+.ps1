[console]::InputEncoding = [System.Text.Encoding]::UTF8
[console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# Подключаем графические библиотеки Windows для стабильной работы в pwsh7
Add-Type -AssemblyName System.Windows.Forms

Write-Host "=== ВЫБОР РЕЖИМА ИСХОДНИКА ===" -ForegroundColor Yellow
Write-Host "1. Обработать ОДИН конкретный файл"
Write-Host "2. Обработать ВСЮ ПАПКУ (пакетный режим)"
Write-Host "3. Проверить файлы до и после ffmpeg на разницу качества видео"
Write-Host "4. Режим 'Видео для Philips Photoframe'"
$mode = Read-Host "Выберите режим (по умолчанию 2)"

if ($mode -eq "4") {
    Write-Host "=== ПЕРЕКОДИРОВАНИЕ ВИДЕО ДЛЯ PHOTOFRAME PHILIPS ===" -ForegroundColor Yellow
    $browserFile = New-Object System.Windows.Forms.OpenFileDialog
    $browserFile.Title = "Выберите видео для перекодирования"

    if ($browserFile.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $INPUT_PATH = $browserFile.FileName
        $isContainer = $false
        Write-Host "Выбран файл: $INPUT_PATH" -ForegroundColor Green
    } else {
        Write-Host "Выбор отменен." -ForegroundColor Yellow
        Pause; exit
    } 

    ffmpeg -hwaccel auto -i $INPUT_PATH -vf "scale=720:576:force_original_aspect_ratio=decrease,pad=720:576:(ow-iw)/2:(oh-ih)/2,fps=24" -c:v mpeg4 -vtag XVID -b:v 2000k -bf 0 -c:a libmp3lame -b:a 128k -ar 44100 "$env:USERPROFILE\Downloads\For_Philips.avi" 
    Write-Host "Успех! Ваш файл находится в папке Download. Enter для завершения работы..."
    Pause; exit
}
if ($mode -eq "3") {
    Write-Host "=== ВЫБОР РЕЖИМА ПРОВЕРКИ ===" -ForegroundColor Yellow
    Write-Host "1. Визуально при помощи подсвечивающихся элементов"
    Write-Host "2. Компьютерная математика"
    $modes = Read-Host "Выберите режим (по умолчанию 1)"
    if ([string]::IsNullOrWhiteSpace($modes)) { $modes = "1" }

    Write-Host "`n=== ВЫБОР ИСХОДНЫХ ФАЙЛОВ ===" -ForegroundColor Yellow

    $browserFile = New-Object System.Windows.Forms.OpenFileDialog
    $browserFile.Title = "Выберите ИСХОДНОЕ видео для сравнения"
    $browserFile.Filter = "Видео|*.mp4;*.mkv;*.mov;*.webm;*.ts;*.mts;*.avi;*.mpg;*.wmv;*.flv;*.3gp;*.m4v;*.roq"

    if ($browserFile.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $INPUT_PATH = $browserFile.FileName
        $isContainer = $false
        Write-Host "Выбран файл: $INPUT_PATH" -ForegroundColor Green
    } else {
        Write-Host "Выбор отменен." -ForegroundColor Yellow
        Pause; exit
    }

    $browserFile = New-Object System.Windows.Forms.OpenFileDialog
    $browserFile.Title = "Выберите ПОЛУЧЕННОЕ видео для сравнения"
    $browserFile.Filter = "Видео|*.mp4;*.mkv;*.mov;*.webm;*.ts;*.mts;*.avi;*.mpg;*.wmv;*.flv;*.3gp;*.m4v;*.roq"

    if ($browserFile.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $SECOND_PATH = $browserFile.FileName
        $isContainer = $false
        Write-Host "Выбран файл: $SECOND_PATH" -ForegroundColor Green
    } else {
        Write-Host "Выбор отменен." -ForegroundColor Yellow
        Pause; exit
    }

    if ($modes -eq "1") {
        $codecArgs = @()
        $cv = Read-Host "Введите видеокодек получаемого видео (-c:v, по умолчанию hevc_nvenc)"
        if ([string]::IsNullOrWhiteSpace($cv)) { $cv = "hevc_nvenc" }

        $colorProfiles = Read-Host "`nHDR10+: p010le `nСамый популярные: p010le, nv12 `nВведите цветовой профиль, если он одинаковый в обоих видео (по умолчанию нет)"
        if (![string]::IsNullOrWhiteSpace($colorProfiles))  { $codecArgs += @("-pix_fmt ", $colorProfiles)  }

        Write-Host "Как проверить выходной файл: все что будет черного цвета - сжжатие идеально справилось, все что подсвечивается ярким цветом - 'испорчено' `nНажмите Enter чтобы продолжить..."
        Pause
        ffmpeg -i $INPUT_PATH -i $SECOND_PATH -filter_complex "blend=all_mode=difference" -c:v $cv $codecArgs -cq 18 "C:\Users\89127\Downloads\ffmpeg_diff.mp4"
        Pause; exit
    }
    if ($modes -eq "2") {
        ffmpeg -i $INPUT_PATH -i $SECOND_PATH -filter_complex psnr -f null -
        Write-Host "Как проверить результат: `nЕсли average больше 45 dB - качество неотличимо от оригинала `nЕсли average между 35-45 dB - изменения не заметны глазу, качество на отлично `nЕсли average ниже 35 dB - качество заметно упало"
    Pause; exit
    }
}

Write-Host "`n=== ВЫБОР ИСХОДНЫХ ПУТЕЙ ===" -ForegroundColor Yellow

if ($mode -eq "1") {
    # Режим одного файла
    $browserFile = New-Object System.Windows.Forms.OpenFileDialog
    $browserFile.Title = "Выберите ИСХОДНЫЙ медиафайл для обработки"
    # Сразу подставляем твой список форматов, чтобы проводник фильтровал лишнее
    $browserFile.Filter = "Медиафайлы|*.mp4;*.mkv;*.mov;*.webm;*.ts;*.mts;*.avi;*.mpg;*.wmv;*.flv;*.3gp;*.m4v;*.roq;*.jpeg;*.jpg;*.gif;*.tif;*.tiff;*.webp;*.png;*.cr2;*.nef;*.wav;*.flac;*.wv;*.ape;*.m4a;*.ogg;*.opus;*.aac;*.mp3;*.mp2;*.wma;*.mid;*.heic;*.bmp|Все файлы|*.*"
    
    if ($browserFile.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $INPUT_PATH = $browserFile.FileName
        $isContainer = $false
        Write-Host "Выбран файл: $INPUT_PATH" -ForegroundColor Green
    } else {
        Write-Host "Выбор отменен." -ForegroundColor Yellow
        Pause; exit
    }
} else {
    # Режим папки (по умолчанию)
    $browserIn = New-Object System.Windows.Forms.FolderBrowserDialog
    $browserIn.Description = "Выберите ИСХОДНУЮ папку со всеми медиафайлами"
    $browserIn.UseDescriptionForTitle = $true

    if ($browserIn.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $INPUT_PATH = $browserIn.SelectedPath
        $isContainer = $true
        Write-Host "Выбрана папка: $INPUT_PATH" -ForegroundColor Green
    } else {
        Write-Host "Выбор отменен." -ForegroundColor Yellow
        Pause; exit
    }
}

# Выбор папки назначения
$browserOut = New-Object System.Windows.Forms.FolderBrowserDialog
$browserOut.Description = "Выберите папку НАЗНАЧЕНИЯ (Нажмите Отмена для авто-создания папки)"
$browserOut.UseDescriptionForTitle = $true

if ($browserOut.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
    $OUTPUT_DIR = $browserOut.SelectedPath
    Write-Host "Папка сохранения: $OUTPUT_DIR" -ForegroundColor Green
} else {
    # Если это папка — создаем "Папка_FFmpeg", если файл — создаем папку "FFmpeg_Output" в той же директории
    $OUTPUT_DIR = $isContainer ? ($INPUT_PATH + "_FFmpeg") : ((Get-Item $INPUT_PATH).DirectoryName + "\FFmpeg_Output")
    Write-Host "Авто-папка сохранения: $OUTPUT_DIR" -ForegroundColor DarkGreen
}

# Кастомное имя
$customName = Read-Host "`nВведите НОВОЕ ИМЯ файлов (Enter для сохранения оригинальных имен)"

# 2. Интерактивная конфигурация ffmpeg
Write-Host "`n=== НАСТРОЙКА КОНФИГУРАЦИИ FFMPEG ===" -ForegroundColor Yellow

# Выбор расширения (контейнера)
Write-Host "Доступные форматы: Видео: mp4, mkv, mov, webm, ts, mts, avi, mpg, wmv, flv, 3gp, m4v, roq`nФото: jpeg, jpg, gif, tif, tiff, webp, png, bmp, cr2, nef`nАудио: wav, flac, wv, ape, m4a, ogg, opus, aac, mp3, mp2, wma, mid`nНе поддерживается: heic"
$ext = Read-Host "Введите расширение выходного файла (по умолчанию mkv)"
if ([string]::IsNullOrWhiteSpace($ext)) { $ext = "mkv" }
if (!$ext.StartsWith(".")) { $ext = "." + $ext }

# Проверяем тип контента (аудио, фото или видео)
$isAudio = $ext -in @('.wav', '.flac', '.wv', '.ape', '.m4a', '.ogg', '.opus', '.aac', '.mp3', '.mp2', '.wma', '.mid')
$isImage = $ext -in @('.jpeg', '.jpg', '.gif', '.tif', '.tiff', '.webp', '.png', '.cr2', '.nef', '.heic', '.bmp')
$isVideo = !$isAudio -and !$isImage

# РАЗДЕЛЯЕМ АРГУМЕНТЫ НА ГРУППЫ ДЛЯ ПРАВИЛЬНОГО ПОРЯДКА В FFMPEG
$hwArgs = @()       # До -i
$ssArgs = @()       # До -i
$afteriArgs = @()   # После -i и до аргументов
$codecArgs = @()    # После -i

if ($isVideo) {
    # --- НАСТРОЙКА ВИДЕО ---
    Write-Host "`n[Настройки Видео]" -ForegroundColor Cyan
    Write-Host "Популярные: hevc_nvenc, h264_nvenc, hevc_qsv, libx264, libx265, libsvtav1, copy"
    $cv = Read-Host "Введите видеокодек -c:v (по умолчанию hevc_nvenc)"
    if ([string]::IsNullOrWhiteSpace($cv)) { $cv = "hevc_nvenc" }
    
    # Аппаратное ускорение декодирования
    $hw = Read-Host "Использовать -hwaccel? (qsv / cuda (не реком.) / d3d11va / dxva2 / Enter для auto)"
    if ([string]::IsNullOrWhiteSpace($hw)) { $hw = "auto" }
    $hwArgs += @("-hwaccel", $hw)
    if ($cv -like "*qsv" -and $hw -like "qsv") {$hwArgs += @("-init_hw_device", "qsv=intel", "-hwaccel_output_format", "qsv") }
    if ($cv -like "*nvenc" -and $hw -like "cuda") {$hwArgs += @("-hwaccel", "cuda", "-extra_hw_frames", "4") }
    if ($hw -like "d3d11va") {$hwArgs += @("-hwaccel_output_format", "d3d11") }

    $codecArgs += @("-c:v", $cv)

    # Качество (CRF / CQ / Global Quality)
        if ($cv -ne "copy") {
        Write-Host "Выберите метод сжатия видео:`n1. По качеству (VBR / CRF / CQ - Рекомендуется)`n2. По битрейту (CBR / Ограниченный средний битрейт)" -ForegroundColor Gray
        $vMode = Read-Host "Введите номер (1 или 2, по умолчанию 1)"

        if ($vMode -eq "2") {
            # Режим кодирования по битрейту (CBR-like / Ограниченный битрейт)
            $bv = Read-Host "Укажите целевой битрейт видео (например: 5M для 5 Мбит/с, 2500k. По умолчанию 4M)"
            if ([string]::IsNullOrWhiteSpace($bv)) { $bv = "4M" }
            
            # Рассчитываем maxrate как 1.5x от базового, чтобы видео не рассыпалось на динамичных сценах
            $codecArgs += @("-b:v", $bv, "-maxrate", $bv, "-bufsize", ($bv -replace 'M','000k' -replace 'k','')) 
            Write-Host "[Инфо] Включен режим фиксированного битрейта $bv" -ForegroundColor DarkYellow
        } else {
            # Наш стандартный режим постоянного качества (Умный VBR)
            $qualityParam = switch -wildcard ($cv) {
                "*nvenc"     { "-cq" }
                "*amf"       { "-qv" }
                "*qsv"       { "-global_quality" }
                "libsvtav1"  { "-crf" }
                default      { "-crf" }
            }
            
            $defaultQ = ($cv -like "libsvtav1") ? "30" : "23"
            $qVal = Read-Host "Укажите качество для $qualityParam (по умолчанию $defaultQ)"
            if ([string]::IsNullOrWhiteSpace($qVal)) { $qVal = $defaultQ }

            if ($cv -like "*nvenc") {
                $codecArgs += @("-cq", $qVal, "-rc:v", "vbr", "-b:v", "0")
            }
            elseif ($cv -like "*amf") {
                $codecArgs += @("-qv", $qVal, "-rc:v", "cqp")
            }
            else {
                $codecArgs += @($qualityParam, $qVal)
            }
        }

        if ($cv -like "*nvenc") {
            $saq = Read-Host "Включить -spatial-aq и -temporal-aq? (0 - нет, Enter - да)"
            if ([string]::IsNullOrWhiteSpace($saq)) { $codecArgs += @("-spatial-aq", "1", "-temporal-aq", "1") }
            
            $lookahead = Read-Host "Включить rc-lookahead (16-20 - оптимально для 24-30 FPS, 32 - потолок (наилучший результат))? (Enter - 32)"
            if ([string]::IsNullOrWhiteSpace($lookahead)) { $lookahead = 32 }
            $codecArgs += @("-rc-lookahead", $lookahead)

            $bFram = Read-Host "Включить опорные B-кадры -bf (4 - максимально (значение должно быть меньше rc-lookahed!))? (по умолчанию 4)"
            if ([string]::IsNullOrWhiteSpace($bFram)) { $bFram = 4 }
            $codecArgs += @("-bf", $bFram)

            if (![string]::IsNullOrWhiteSpace($bFram)) { $bRefMod = Read-Host "Включить степень опоры на B-кадры -b_ref_mode (each - любой может быть опорой, middle - опора только середина группы, disabled - нет опоры)? \n(по умолчанию each)" }
            if ([string]::IsNullOrWhiteSpace($bRefMod)) { $bRefMod = "each" }
            $codecArgs += @("-b_ref_mode", $bRefMod)
        }
        $maxrate = Read-Host "Указать максимальный битрейт? (Например: 800k, по умолчанию нет)"
        if (![string]::IsNullOrWhiteSpace($maxrate)) { $codecArgs += @("-maxrate", $maxrate) }
        $bufsize = Read-Host "Выделить размер буфера? (Стандартно в двое больше максимального битрейта (например: 1600k), по умолчанию нет)"
        if (![string]::IsNullOrWhiteSpace($bufsize)) { $codecArgs += @("-bufsize", $bufsize) }

        $flagss = Read-Host "Требуется ли перенести все данные в начало видео (вся информация о кадрах в начале для удобства плеерам)? (0 - нет, Enter - да)"
        if ([string]::IsNullOrWhiteSpace($flagss)) { $codecArgs += @("-movflags", "+faststart") }

        if ($cv -like "*nvenc" -and $cv -ne "h264_nvenc") {
            $colorNvenc = Read-Host "Для этого NVENC можно выбрать HDR, включить? (1 - да, по умолчанию нет)"
            if ($colorNvenc -eq "1") { $codecArgs += @("-pix_fmt", "p010le", "-colorspace", "bt2020nc", "-color_primaries", "bt2020", "-color_trc", "smpte2084") }
        }
        if ([string]::IsNullOrWhiteSpace($colorNvenc)) {
            $colorProfiles = Read-Host "`nHDR10+: p010le `nСамый популярный SDR: nv12 `nУказать цветовой профиль? (по умолчанию нет)"
            if (![string]::IsNullOrWhiteSpace($colorProfiles)) { $codecArgs += @("-pix_fmt", $colorProfiles) }
        }

        if ($cv -like "libsvtav1") {
            # Пресет 5 или 6 — это идеальный баланс скорости и сжатия для домашнего использования
            $presetOpt = Read-Host "Укажите скорость -preset для SVT-AV1 (0-13, где 5 - баланс, 7 - быстро. Enter для дефолта 5)"
            if ([string]::IsNullOrWhiteSpace($presetOpt)) { $presetOpt = "5" }
            $codecArgs += @("-preset", $presetOpt)
        } 
        elseif ($cv -like "*nvenc") {
            # Пресет 5 или 6 — это идеальный баланс скорости и сжатия для домашнего использования
            $presetOptNvenc = Read-Host "Указать -preset для NVENC (p1 - скорость, p7 - качество сжатия)? По умолчанию p5)"
            if ([string]::IsNullOrWhiteSpace($presetOptNvenc)) { $presetOptNvenc = "p5" }
            $codecArgs += @("-preset", $presetOptNvenc)
        }
        else {
            $defaultPreset = ($cv -like "*qsv") ? "fast" : ""
            $presets = Read-Host "Включить -preset (slow или fast и т.п.)? (по умолчанию нет)"
            if ([string]::IsNullOrWhiteSpace($presets) -and $cv -like "*qsv") { $presets = $defaultPreset }
            if (![string]::IsNullOrWhiteSpace($presets)) { $codecArgs += @("-preset", $presets) }
        }

        if (![string]::IsNullOrWhiteSpace($presetOptNvenc)) { 
            $tune = Read-Host "Указать -tune (hq - лучшее сжатие, ll - для стриминга, ull - для игр в облаке, lossless)? (по умолчанию hq)"
            if ([string]::IsNullOrWhiteSpace($tune)) { $tune = "hq" }
            $codecArgs += @("-tune", $tune)
        }

        $defaultG = ($cv -like "*qsv") ? "240" : ""
        $gGgG = Read-Host "Включить размеренный интервал ключевых кадров? (по умолчанию нет)"
        if ([string]::IsNullOrWhiteSpace($gGgG) -and $cv -like "*qsv") { $gGgG = $defaultG }
        if (![string]::IsNullOrWhiteSpace($gGgG)) { $codecArgs += @("-g", $gGgG) }

        # Дополнительные кастомные флаги для видео (например пресеты)
        $vExtra = Read-Host "Дополнительные флаги видео, например: `n-vf 'hwdownload,format=nv12,hwupload=extra_hw_frames=128' (для qsv intel обязательно выбрать требуемые настройки)`nEnter если не нужны"
        if (![string]::IsNullOrWhiteSpace($vExtra)) { $codecArgs += ($vExtra -split ' ') }

        Write-Host ""
        $ss = Read-Host "Нужно начало таймкода -ss? (например: 03:16:45. Enter если не нужен)"
        if (![string]::IsNullOrWhiteSpace($ss)) { $ssArgs += @("-ss", $ss) }
        $to = Read-Host "Нужен конец таймкода -to? (например: 07:35:19. Enter если не нужен)"
        if (![string]::IsNullOrWhiteSpace($to)) { $ssArgs += @("-to", $to) }
    }

    # --- НАСТРОЙКА ЗВУКА В ВИДЕО (ОБНОВЛЕННАЯ С VBR/CBR) ---
    Write-Host "`n[Настройки Аудио в видео]" -ForegroundColor Cyan
    Write-Host "Популярные: copy, aac, mp3, libopus"
    $ca = Read-Host "Введите аудиокодек -c:a (по умолчанию copy)"
    if ([string]::IsNullOrWhiteSpace($ca)) { $ca = "copy" }
    $codecArgs += @("-c:a", $ca)
    
    if ($ca -ne "copy") {
        Write-Host "Выберите режим битрейта аудио:`n1. CBR (Постоянный, например 320k)`n2. VBR (Переменный, оптимизированный)" -ForegroundColor Gray
        $abode = Read-Host "Введите номер (1 или 2, по умолчанию 1)"
        
        if ($abode -eq "2") {
            # Настройка VBR для аудио
            if ($ca -eq "mp3" -or $ca -eq "libmp3lame") {
                $vbrQ = Read-Host "Укажите качество VBR для MP3 (0-9, где 0 - лучшее (~245k), 4 - баланс, по умолчанию 0)"
                if ([string]::IsNullOrWhiteSpace($vbrQ)) { $vbrQ = "0" }
                $codecArgs += @("-q:a", $vbrQ)
            } else {
                # Для AAC/Opus VBR включается встроенными механизмами при указании целевого битрейта
                $ba = Read-Host "Укажите целевой битрейт VBR (например: 192k, 256k, по умолчанию 256k)"
                if ([string]::IsNullOrWhiteSpace($ba)) { $ba = "256k" }
                $codecArgs += @("-b:a", $ba)
            }
        } else {
            # Стандартный CBR
            $ba = Read-Host "Введите постоянный битрейт CBR (например: 128k, 192k, 320k, по умолчанию 320k)"
            if ([string]::IsNullOrWhiteSpace($ba)) { $ba = "320k" }
            $codecArgs += @("-b:a", $ba)
        }
    }

} elseif ($isAudio) {
    # --- НАСТРОЙКА ЧИСТОГО АУДИОФАЙЛА (С VBR/CBR) ---
    Write-Host "`n[Настройки Аудиофайла]" -ForegroundColor Cyan
    Write-Host "Популярные кодеки: libmp3lame (mp3), flac, pcm_s16le (wav), libopus (opus), aac"
    $ca = Read-Host "Введите кодек -c:a (Enter для авто-выбора ffmpeg)"
    if (![string]::IsNullOrWhiteSpace($ca)) { $codecArgs += @("-c:a", $ca) }
    
    $requiresBitrate = $ext -in @('.mp3', '.opus', '.aac', '.ogg', '.m4a')
    if ($requiresBitrate -and $ca -ne "copy") {
        Write-Host "Выберите режим битрейта:`n1. CBR (Постоянный)`n2. VBR (Переменный)" -ForegroundColor Gray
        $abode = Read-Host "Введите номер (1 или 2, по умолчанию 1)"
        
        if ($abode -eq "2") {
            if ($ext -eq ".mp3" -or $ca -like "*mp3*") {
                $vbrQ = Read-Host "Укажите качество VBR для MP3 (0-9, где 0 - макс (~245k), по умолчанию 0)"
                if ([string]::IsNullOrWhiteSpace($vbrQ)) { $vbrQ = "0" }
                $codecArgs += @("-q:a", $vbrQ)
            } else {
                $ba = Read-Host "Введите целевой битрейт VBR (например: 160k, 256k)"
                if (![string]::IsNullOrWhiteSpace($ba)) { $codecArgs += @("-b:a", $ba) }
            }
        } else {
            $defaultBitrate = switch ($ext) {
            ".mp3"  { "320k" }
            ".opus" { "160k" }
            ".aac"  { "256k" }
            ".m4a"  { "256k" }
            ".ogg"  { "192k" }
            default { "192k" }
        }
            $ba = Read-Host "Введите постоянный битрейт CBR (Enter для дефолта $defaultBitrate)"
            if ([string]::IsNullOrWhiteSpace($ba)) { $ba = $defaultBitrate }
            $codecArgs += @("-b:a", $ba)
        }
    }

} elseif ($isImage) {
    # --- НАСТРОЙКА ФОТО / GIF ---
    Write-Host "`n[Настройки Изображений/GIF]" -ForegroundColor Cyan
    
    # Принудительно включаем автоповорот на основе EXIF-данных для всех фото
    $hwArgs += @("-autorotate")

    if ($ext -eq ".gif") {
        $gifOpt = Read-Host "Использовать качественную палитру для GIF? (y/n, по умолчанию y)"
        if ([string]::IsNullOrWhiteSpace($gifOpt) -or $gifOpt -eq "y") {
            $codecArgs += @("-filter_complex", "[0:v] palettegen [p]; [0:v][p] paletteuse=diff_mode=1")
        }
    } elseif ($ext -in @('.jpg', '.jpeg')) {
        $qscale = Read-Host "Укажите качество JPEG -qscale:v (1-31, где 1 - топ, по умолчанию 2)"
        if ([string]::IsNullOrWhiteSpace($qscale)) { $qscale = "2" }
        $codecArgs += @("-qscale:v", $qscale)
        
    } elseif ($ext -eq ".png") {
        $comp = Read-Host "Укажите уровень сжатия PNG (0 - без сжатия/быстро, 9 - макс сжатие/медленно, по умолчанию 5)"
        if ([string]::IsNullOrWhiteSpace($comp)) { $comp = "5" }
        $codecArgs += @("-compression_level", $comp)
        
    } elseif ($ext -eq ".webp") {
        $webpQuality = Read-Host "Укажите качество WebP (0-100, по умолчанию 100. Или введите 'lossless')"
        if ([string]::IsNullOrWhiteSpace($webpQuality)) { $webpQuality = "100" }
        if ($webpQuality -eq "lossless") {
            $codecArgs += @("-lossless", "1")
        } else {
            $codecArgs += @("-q:v", $webpQuality)
        }
    } elseif ($ext -eq ".heic") {
        Write-Host "Кодирование HEIC невозможно средствами FFmpeg" -ForegroundColor Gray
        Write-Host "Операция отменена." -ForegroundColor Yellow
        Pause; exit
    } elseif ($ext -eq ".bmp") {
        Write-Host "Настройка для bmp автоматическая"
    }
}

# 3. Сбор списка файлов
$videoExt = @('*.mp4', '*.mkv', '*.mov', '*.webm', '*.ts', '*.mts', '*.avi', '*.mpg', '*.wmv', '*.flv', '*.3gp', '*.m4v')
$imageExt = @('*.jpeg', '*.jpg', '*.gif', '*.tif', '*.tiff', '*.webp', '*.png', '*.cr2', '*.nef')
$audioExt = @('*.wav', '*.flac', '*.wv', '*.ape', '*.m4a', '*.ogg', '*.opus', '*.aac', '*.mp3', '*.mp2', '*.wma', '*.mid')

# Объединяем все массивы в один общий список поиска
$allExtensions = $videoExt + $imageExt + $audioExt

$files = @()

# Проверяем, что именно выбрал пользователь на первом шаге
if ($isContainer) {
    # Режим папки: ищем внутри неё все файлы по списку расширений с рекурсией
    $files = Get-ChildItem -Path $INPUT_PATH -Include $allExtensions -File -Recurse
} else {
    # Режим одного файла: просто берём этот конкретный файл
    $files = Get-Item -Path $INPUT_PATH
}

if ($null -eq $files -or $files.Count -eq 0) { 
    Write-Host "Файлы для обработки не найдены." -ForegroundColor Yellow
    Pause; exit 
}

# 4. Основной цикл пакетной обработки
$counter = 1
foreach ($file in $files) {
    if ($isContainer) {
        $relativePath = $file.DirectoryName.Replace($INPUT_PATH, "").TrimStart('\')
        $targetFolder = Join-Path $OUTPUT_DIR $relativePath
    } else {
        $targetFolder = $OUTPUT_DIR
    }
    
    if (!(Test-Path -Path $targetFolder)) { New-Item -ItemType Directory -Path $targetFolder -Force | Out-Null }

    if (![string]::IsNullOrWhiteSpace($customName)) {
        $finalName = ($files.Count -gt 1) ? "${customName}_$counter" : $customName
    } else {
        $finalName = $file.BaseName
    }

    Write-Host "`n--- [$counter / $($files.Count)] Обработка: $($file.FullName) ---" -ForegroundColor Cyan
    $metaInjectArgs = @("-copy_unknown", "-map_metadata", "0")
    $outputFilePath = Join-Path $targetFolder ($finalName + $ext)
    # Сборка и запуск ffmpeg
    $currentArgs = $hwArgs + $ssArgs + @("-i", $file.FullName) + $afteriArgs + $codecArgs + $metaInjectArgs + @("-id3v2_version", "3", "-y", $outputFilePath)
    Write-Host "Запуск: ffmpeg $($currentArgs -join ' ')" -ForegroundColor Gray
    & ffmpeg $currentArgs

    $counter++
}

Write-Host "`n[УСПЕХ] Все файлы ($($files.Count) шт.) успешно обработаны! Результат в: $OUTPUT_DIR" -ForegroundColor Green
Pause