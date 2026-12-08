<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ReUse Hub</title>
    <link rel="stylesheet" href="/style.css">
    <link rel="icon" type="image/png" href="/icon.png">
    <link rel="stylesheet" href="https://unpkg.com/leaflet/dist/leaflet.css" />

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <script src="https://unpkg.com/leaflet/dist/leaflet.js"></script>
</head>
<body>

<header>
    <div class="header-left">
        <#if user.email??>
        <div class="notification-wrapper">
            <img id="notificationIcon" class="notification-image" src="/notification_icon.png">
            <span id="notificationBadge" class="notification-badge" style="display: none;"></span>
        </div>
    </#if>
</div>
<a href="/">ReUse Hub</a>
<div id="toggleMenu" class="account-logo-container">
    <#if user.email??>
    <img class="coins-image" src="/coins_logo.png">
    <div class="coins-container">${user.getCoins()}</div>
    <img class="account-logo-image" src="/avatars/${user.avatar.id?string('0')}">
    <#else>
    <img class="account-logo-image" src="/default_avatar.png">
    </#if>

    <img class="dropdown-icon" src="/dropdown-logo.png">
</div>
<div class="header-right"></div>
</header>

<div class="body-flex">
    <main class="main-flex">

        <div id="menu" class="user-menu-container">
            <div class="user-menu-inner">
                <#if user.email??>
                <img class="user-avatar" src="/avatars/${user.avatar.id?string('0')}" alt="avatar">
                    <div class="user_menu-name">${user.name}</div>

                    <div class="euro_exchange_rate_container">
                        1 EUR — ${euro_exchange_rate} UAH
                    </div>

                    <div class="material-statistics-container">
                        <canvas id="userMaterialsChart" width="100%" height="20"></canvas>
                        <div class="legend-container">
                            <div class="legend-item">
                                <div class="legend-item-color-plastic"></div>
                                <div class="legend-item-title">Plastic</div>
                            </div>
                            <div class="legend-item">
                                <div class="legend-item-color-metal"></div>
                                <div class="legend-item-title">Metal</div>
                            </div>
                            <div class="legend-item">
                                <div class="legend-item-color-glass"></div>
                                <div class="legend-item-title">Glass</div>
                            </div>
                            <div class="legend-item">
                                <div class="legend-item-color-co2"></div>
                                <div class="legend-item-title">CO<sub>2</sub></div>
                            </div>
                        </div>
                    </div>

                    <form action="/profile/${user.id?string('0')}" method="post">
                        <input class="user-menu-private-page-text" type="submit" name="profile" value="Profile"/>
                        <input type="hidden" name="_csrf" value="${_csrf.token}"/>
                    </form>

                    <#if user.isAdmin()>
                    <a class="user-menu-admin-link" href="/admin">Admin Panel</a>
                </#if>

                <form action="/logout" method="post">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <input class="user-menu-quit-text" type="submit" value="Log out"/>
                </form>
                <#else>
                <img class="user-avatar" src="/default_avatar.png" alt="avatar">
                    <a class="burger_menu_authorize burger_btn-base" href="/login">Sign in</a>
                </#if>
            </div>
        </div>

        <div id="notificationMenu" class="notifications-container">
            <#list notifications as notification>
            <div id="notification-${notification.id?string('0')}" class="notification-container <#if !notification.read>unread</#if>" onclick="markAsRead(${notification.id?string('0')})">
                <div class="notification-date-container">
                    ${notification.shortDateOfOperation}
                </div>

                <#if notification.rewardType == "INFO_SELLER">
                <div class="notification-text-container">
                    Exchange offer received! ${notification.sellerName} wants to trade for your <a href="/products/${notification.productId?string('0')}">${notification.productTitle}</a>.
                </div>
                <#elseif notification.rewardType == "INFO_USER">
                <div class="notification-text-container">
                    Exchange offer sent for <a href="/products/${notification.productId?string('0')}">${notification.productTitle}</a>!
                </div>
                <#elseif notification.rewardType == "USER_EXCHANGE_DATA_RECEIVED">
                <div class="notification-text-container">
                    ${notification.rewardType.operationType} for <a href="/products/${notification.productId?string('0')}">${notification.productTitle}</a>!
                </div>
                <#else>
                <div class="notification-text-container">
                    You've got +${notification.rewardAmount}
                    <img class="coins-image-notifications" src="/coins_logo.png">
                    for ${notification.rewardType.operationType}: ${notification.productTitle}!
                </div>
            </#if>

            <div class="notification-time-container">
                ${notification.dateOfOperation.getHour()?string("00")} : ${notification.dateOfOperation.getMinute()?string("00")}
            </div>

            <form action="/notifications/delete/${notification.id?string('0')}" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <button type="submit" onclick="deleteNotification(event, ${notification.id?string('0')})" class="delete-notification-button">
                    <img class="cancel-image-notification" src="/cancel_logo.png">
                </button>
            </form>
        </div>
        <#else>
        <div class="no-notifications-text">No notifications</div>
    </#list>
</div>

<section class="title-text-section">
    <div class="marketplace-title">
        Welcome to the ReUse Hub reuse section — explore the map to find nearby drop-off points and give your materials a second chance!
    </div>
</section>

<center>
    <div class="reuse-dropdowns">
        <#if user.isAdmin()>
        <button id="addPlaceButton" class="add-place-button" type="button" onclick="startLocationSelection()">Add Place</button>
        <div id="mapSelectHint" style="display: none; background: #198754; color: #fff; padding: 8px 16px; border-radius: 8px; margin-bottom: 10px; font-weight: 500; align-items: center; gap: 12px;">
            <span>📍 Click on the map to choose the location</span>
            <button type="button" class="btn btn-sm btn-light" onclick="cancelLocationSelection()">Cancel</button>
        </div>
    </#if>

    <div class="dropdown mb-3">
        <button class="btn btn-primary dropdown-toggle" type="button" id="dropdownCountryButton" data-bs-toggle="dropdown" aria-expanded="false">
            Select Country
        </button>
        <ul class="dropdown-menu" aria-labelledby="dropdownCountryButton">
            <li><button class="dropdown-item" onclick="selectCountry(event, 'Ukraine')">Ukraine</button></li>
            <li><button class="dropdown-item" onclick="selectCountry(event, 'Romania')">Romania</button></li>
        </ul>
    </div>

    <div class="dropdown mb-3">
        <button class="btn btn-secondary dropdown-toggle" type="button" id="dropdownRegionButton" data-bs-toggle="dropdown" aria-expanded="false" disabled>
            Select Region
        </button>
        <ul class="dropdown-menu" id="regionDropdownMenu" aria-labelledby="dropdownRegionButton">
        </ul>
    </div>
</div>

<div class="add-place-window">
    <div id="addPlaceForm" class="add-place-container">
        <div class="add-product-top-container">
            <div class="add-title">
                Add place
            </div>
            <div class="close-button-container">
                <button id="close-button" type="button" class="close-button" data-bs-dismiss="toast" aria-label="Close">X</button>
            </div>
        </div>

        <div class="form-add-container">
            <form id="productFormToast" action="/places/create" method="post" enctype="multipart/form-data">
                <input type="hidden" name="_csrf" value="${_csrf.token}"/>

                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="floatingTitle" name="title" placeholder="Name..." required>
                    <label for="floatingTitle">Name :</label>
                </div>

                <div class="form-floating mb-3">
                    <input type="number" step="any" class="form-control" id="floatingLatitude" name="latitude" placeholder="Latitude..." required>
                    <label for="floatingLatitude">Latitude :</label>
                </div>

                <div class="form-floating mb-3">
                    <input type="number" step="any" class="form-control" id="floatingLongitude" name="longitude" placeholder="Longitude..." required>
                    <label for="floatingLongitude">Longitude :</label>
                </div>

                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="floatingCity" name="city" placeholder="City..." required>
                    <label for="floatingCity">City :</label>
                </div>

                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="floatingAddress" name="address" placeholder="Address..." required>
                    <label for="floatingAddress">Address :</label>
                </div>

                <div class="form-floating mb-3">
                    <input type="text" class="form-control" id="floatingDescription" name="description" placeholder="Description..." required>
                    <label for="floatingDescription">Description :</label>
                </div>

                <input type="hidden" name="paper" id="1" value="false">
                <input type="hidden" name="plastic" id="2" value="false">
                <input type="hidden" name="glass" id="3" value="false">
                <input type="hidden" name="metal" id="4" value="false">

                <div class="icon-container">
                    <div class="icon" id="icon1">
                        <img src="/paper1.png" alt="Paper">
                    </div>
                    <div class="icon" id="icon2">
                        <img src="/plastic.png" alt="Plastic">
                    </div>
                    <div class="icon" id="icon3">
                        <img src="/glass1.png" alt="Glass">
                    </div>
                    <div class="icon" id="icon4">
                        <img src="/metal1.png" alt="Metal">
                    </div>
                </div>

                <div class="add-subtitle">Add photos to the place</div>

                <div class="add-files-container">
                    <label for="file1" class="file-upload-btn">Select file</label>
                    <input type="file" name="file1" id="file1" required>

                    <label for="file2" class="file-upload-btn">Select file</label>
                    <input type="file" name="file2" id="file2">

                    <label for="file3" class="file-upload-btn">Select file</label>
                    <input type="file" name="file3" id="file3">
                </div>

                <div class="confirm-adding-container">
                    <p id="file-error" style="color: red; display: none;">Please select a file!</p>
                    <input class="add-button-confirm" type="submit" value="Add">
                </div>
            </form>
        </div>
    </div>
</div>
</center>

<div class="map">
<div id="map"></div>
</div>

        </main>
        </div>

<footer>
<div class="empty-container"></div>
<div class="footer-container">
    <div class="footer-element">
        <a href="/main">Home</a>
    </div>
    <div class="footer-element">
        <a href="/#carousel_0b16" data-page-id="65053303">Contacts</a>
    </div>
    <div class="footer-element">
        <a href="/#carousel_840a" data-page-id="65053303">Reviews</a>
    </div>
    <div class="footer-element">
        <a href="/#carousel_acb2" data-page-id="65053303">Feedback</a>
    </div>
</div>
<div class="footer-bottom-element">
    <a class="footer-link" href="/">ReUse Hub &#xa9; 2025</a>
</div>
<div class="empty-container"></div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.1/dist/js/bootstrap.bundle.min.js"></script>

<script>
const allMarkers = [];
const map = L.map('map', {zoomControl: false}).setView([49.0, 31.0], 6);

L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    maxZoom: 19
}).addTo(map);

// Тестовий маркер для перевірки
L.marker([50.4501, 30.5234]).addTo(map).bindPopup("<b>Kyiv</b>");

<#if places??>
    <#list places as place>
    <#assign latitude = place.latitude?string?replace(",", ".") />
    <#assign longitude = place.longitude?string?replace(",", ".") />

    var popupContent = "<b>${place.name}</b><br>${place.description}<br><b>City:</b> ${place.city}<br><b>Address:</b> ${place.address}<br><b>Recycling Materials:</b><br>";
    <#if place.paper == true>
        popupContent += '<img src="/paper1.png" alt="Paper" class="tooltip-icon selected" title="Paper (Recyclable)"> ';
    <#else>
        popupContent += '<img src="/paper1.png" alt="Paper" class="tooltip-icon" title="Paper (Not Recyclable)"> ';
    </#if>

    <#if place.plastic == true>
        popupContent += '<img src="/plastic.png" alt="Plastic" class="tooltip-icon selected" title="Plastic (Recyclable)"> ';
    <#else>
        popupContent += '<img src="/plastic.png" alt="Plastic" class="tooltip-icon" title="Plastic (Not Recyclable)"> ';
    </#if>

    <#if place.glass == true>
        popupContent += '<img src="/glass1.png" alt="Glass" class="tooltip-icon selected" title="Glass (Recyclable)"> ';
    <#else>
        popupContent += '<img src="/glass1.png" alt="Glass" class="tooltip-icon" title="Glass (Not Recyclable)"> ';
    </#if>

    <#if place.metal == true>
        popupContent += '<img src="/metal1.png" alt="Metal" class="tooltip-icon selected" title="Metal (Recyclable)"> ';
    <#else>
        popupContent += '<img src="/metal1.png" alt="Metal" class="tooltip-icon" title="Metal (Not Recyclable)"> ';
    </#if>

    var marker = L.marker([${latitude}, ${longitude}]).addTo(map);
    marker.bindPopup(popupContent);
    allMarkers.push(marker);
    </#list>
</#if>

// --- Додавання нової точки кліком по карті ---
// --- Покрокове додавання точки: 1) кнопка -> 2) клік по карті -> 3) форма ---
let newPlaceMarker = null;
let isSelectingLocation = false;

function startLocationSelection() {
    isSelectingLocation = true;
    const hint = document.getElementById('mapSelectHint');
    const mapDiv = document.getElementById('map');
    const addPlaceForm = document.getElementById('addPlaceForm');

    if (addPlaceForm) addPlaceForm.classList.remove('active');
    if (hint) hint.style.display = 'inline-flex';
    if (mapDiv) mapDiv.style.cursor = 'crosshair';
}

function cancelLocationSelection() {
    isSelectingLocation = false;
    const hint = document.getElementById('mapSelectHint');
    const mapDiv = document.getElementById('map');
    const addPlaceForm = document.getElementById('addPlaceForm');

    if (hint) hint.style.display = 'none';
    if (mapDiv) mapDiv.style.cursor = '';
    if (addPlaceForm) addPlaceForm.classList.remove('active');

    if (newPlaceMarker) {
        map.removeLayer(newPlaceMarker);
        newPlaceMarker = null;
    }
}

async function fillLocationFromCoords(lat, lng) {
    const latInput = document.getElementById('floatingLatitude');
    const lngInput = document.getElementById('floatingLongitude');
    const cityInput = document.getElementById('floatingCity');
    const addressInput = document.getElementById('floatingAddress');

    if (!latInput || !lngInput) return;

    latInput.value = lat.toFixed(6);
    lngInput.value = lng.toFixed(6);

    cityInput.value = 'Loading...';
    addressInput.value = 'Loading...';

    try {
        const response = await fetch(
            'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=' + lat + '&lon=' + lng + '&accept-language=en'
        );
        const data = await response.json();
        const addr = data.address || {};

        const city = addr.city || addr.town || addr.village || addr.municipality || addr.county || '';
        const road = addr.road || addr.pedestrian || addr.suburb || '';
        const houseNumber = addr.house_number ? ', ' + addr.house_number : '';

        cityInput.value = city;
        addressInput.value = (road + houseNumber).trim();
    } catch (error) {
        console.error('Geocoding error:', error);
        cityInput.value = '';
        addressInput.value = '';
    }
}

map.on('click', function (e) {
    // Реагуємо на клік тільки після натискання кнопки "Add Place"
    if (!isSelectingLocation) return;

    const addPlaceForm = document.getElementById('addPlaceForm');
    const hint = document.getElementById('mapSelectHint');
    const mapDiv = document.getElementById('map');
    if (!addPlaceForm) return;

    const { lat, lng } = e.latlng;

    if (newPlaceMarker) {
        newPlaceMarker.setLatLng([lat, lng]);
    } else {
        newPlaceMarker = L.marker([lat, lng], { draggable: true }).addTo(map);
        newPlaceMarker.bindPopup("New reuse point").openPopup();

        newPlaceMarker.on('dragend', function (event) {
            const pos = event.target.getLatLng();
            fillLocationFromCoords(pos.lat, pos.lng);
        });
    }

    // Вимикаємо режим прицілу і відкриваємо форму для заповнення назви та матеріалів
    isSelectingLocation = false;
    if (hint) hint.style.display = 'none';
    if (mapDiv) mapDiv.style.cursor = '';

    fillLocationFromCoords(lat, lng);
    addPlaceForm.classList.add('active');
});

// --- Навігація по країнах та регіонах ---
let selectedCountry = null;

const oblastCoordinates = {
    "Cherkasy Oblast": [49.4444, 32.0590],
    "Chernihiv Oblast": [51.9794, 31.8697],
    "Chernivtsi Oblast": [48.2972, 25.9352],
    "Dnipropetrovsk Oblast": [48.4647, 35.0462],
    "Donetsk Oblast": [48.0159, 37.8028],
    "Ivano-Frankivsk Oblast": [48.9220, 24.7105],
    "Kharkiv Oblast": [49.9935, 36.2304],
    "Kherson Oblast": [46.6356, 32.6167],
    "Khmelnytskyi Oblast": [49.4191, 27.0290],
    "Kirovohrad Oblast": [48.5074, 32.2597],
    "Kyiv Oblast": [50.4501, 30.5234],
    "Luhansk Oblast": [48.5678, 39.2986],
    "Lviv Oblast": [49.8397, 24.0297],
    "Mykolaiv Oblast": [46.9750, 32.0010],
    "Odesa Oblast": [46.4825, 30.7343],
    "Poltava Oblast": [49.5893, 34.5517],
    "Rivne Oblast": [50.6194, 26.2516],
    "Sumy Oblast": [50.9077, 34.7986],
    "Ternopil Oblast": [49.5531, 25.5948],
    "Vinnytsia Oblast": [49.2331, 28.4680],
    "Volyn Oblast": [50.7385, 25.3943],
    "Zakarpattia Oblast": [48.5792, 22.3133],
    "Zaporizhzhia Oblast": [47.8388, 35.1396],
    "Zhytomyr Oblast": [50.4500, 28.1132],
    "Crimea": [44.9522, 34.1025],
    "Kyiv": [50.4501, 30.5234]
};

function updateMapDisplayMode(oblastName) {
    if (oblastName === "Kyiv") {
        map.setView([50.4501, 30.5234], 12);
    } else if (oblastCoordinates[oblastName]) {
        map.setView(oblastCoordinates[oblastName], 8);
    } else {
        map.setView([49.0, 31.0], 6);
    }
}

const countyCoordinates = {
    "Alba": [46.0667, 23.5833],
    "Arad": [46.1833, 21.3167],
    "Argeș": [44.8667, 24.8667],
    "Bacău": [46.5667, 26.9167],
    "Bihor": [47.0667, 21.9333],
    "Bistrița-Năsăud": [47.1333, 24.5000],
    "Botoșani": [47.7500, 26.6667],
    "Brașov": [45.6667, 25.6167],
    "Brăila": [45.2667, 27.9667],
    "București": [44.4328, 26.1043],
    "Buzău": [45.1500, 26.8333],
    "Caraș-Severin": [45.2667, 21.8833],
    "Călărași": [44.2000, 27.3333],
    "Cluj": [46.7667, 23.5833],
    "Constanța": [44.1833, 28.6500],
    "Covasna": [45.8500, 26.1833],
    "Dâmbovița": [44.9333, 25.4500],
    "Dolj": [44.3167, 23.8000],
    "Galați": [45.4500, 28.0500],
    "Giurgiu": [43.9000, 25.9667],
    "Gorj": [45.0333, 23.2667],
    "Harghita": [46.3667, 25.6667],
    "Hunedoara": [45.7500, 22.9000],
    "Ialomița": [44.6000, 27.3667],
    "Iași": [47.1667, 27.5833],
    "Ilfov": [44.5000, 26.2000],
    "Maramureș": [47.6667, 23.5833],
    "Mehedinți": [44.6167, 22.6667],
    "Mureș": [46.5500, 24.5667],
    "Neamț": [46.9500, 26.3333],
    "Olt": [44.4167, 24.3667],
    "Prahova": [45.0000, 26.0000],
    "Satu Mare": [47.7833, 22.8667],
    "Sălaj": [47.2000, 23.0500],
    "Sibiu": [45.8000, 24.1500],
    "Suceava": [47.6333, 26.2500],
    "Teleorman": [43.9500, 25.3333],
    "Timiș": [45.7500, 21.2500],
    "Tulcea": [45.1833, 28.8000],
    "Vaslui": [46.6333, 27.7333],
    "Vâlcea": [45.1167, 24.3667],
    "Vrancea": [45.9500, 27.0000]
};

function updateCountyMapDisplay(countyName) {
    if (countyName === "București") {
        map.setView([44.4328, 26.1043], 12);
    } else if (countyCoordinates[countyName]) {
        map.setView(countyCoordinates[countyName], 9);
    } else {
        map.setView([45.9432, 24.9668], 6);
    }
}

const ukraineRegions = Object.keys(oblastCoordinates).map(name => ({ name }));
const romaniaRegions = Object.keys(countyCoordinates).map(name => ({ name }));

function selectCountry(e, country) {
    if (e) e.preventDefault();

    selectedCountry = country;
    document.getElementById('dropdownCountryButton').textContent = country;

    const regionButton = document.getElementById('dropdownRegionButton');
    regionButton.disabled = false;
    regionButton.textContent = "Select Region";

    updateRegionsDropdown();
}

function updateRegionsDropdown() {
    const regionDropdown = document.getElementById('regionDropdownMenu');
    regionDropdown.innerHTML = '';

    let regions = [];
    if (selectedCountry === 'Ukraine') {
        regions = ukraineRegions;
    } else if (selectedCountry === 'Romania') {
        regions = romaniaRegions;
    }

    regions.forEach(region => {
        const li = document.createElement('li');
        const button = document.createElement('button');
        button.className = 'dropdown-item';
        button.textContent = region.name;
        button.onclick = (e) => selectRegion(e, region.name);
        li.appendChild(button);
        regionDropdown.appendChild(li);
    });
}

function selectRegion(e, regionName) {
    if (e) e.preventDefault();

    document.getElementById('dropdownRegionButton').textContent = regionName;

    if (selectedCountry === 'Ukraine') {
        updateMapDisplayMode(regionName);
    } else if (selectedCountry === 'Romania') {
        updateCountyMapDisplay(regionName);
    }
}
</script>

<script>
const closeButton = document.getElementById("close-button");
if (closeButton) {
    closeButton.addEventListener("click", function () {
        cancelLocationSelection();
    });
}

const icons = document.querySelectorAll('.icon');
icons.forEach(icon => {
    icon.addEventListener('click', function() {
        const iconId = icon.id;
        const input = document.getElementById(iconId.replace('icon', '').toLowerCase());

        if (icon.classList.contains('selected')) {
            icon.classList.remove('selected');
            input.value = 'false';
        } else {
            icon.classList.add('selected');
            input.value = 'true';
        }
    });
});
</script>

<script>
const toggleMenu = document.getElementById("toggleMenu");
const menu = document.getElementById("menu");
let hideTimeout;

if (toggleMenu && menu) {
    toggleMenu.addEventListener("click", function () {
        if (menu.classList.contains("active")) {
            menu.classList.remove("active");
            clearTimeout(hideTimeout);
            hideTimeout = setTimeout(() => {
                menu.style.visibility = "hidden";
            }, 300);
        } else {
            clearTimeout(hideTimeout);
            menu.style.visibility = "visible";
            menu.classList.add("active");
            document.addEventListener("click", function (event) {
                if (!menu.contains(event.target) && !toggleMenu.contains(event.target)) {
                    menu.classList.remove("active");
                }
            });
        }
    });
}

const notificationIcon = document.getElementById("notificationIcon");
const notificationModule = document.getElementById("notificationMenu");

if (notificationIcon && notificationModule) {
    notificationIcon.addEventListener("click", function () {
        if (notificationModule.classList.contains("active")) {
            notificationModule.classList.remove("active");
            clearTimeout(hideTimeout);
            hideTimeout = setTimeout(() => {
                notificationModule.style.visibility = "hidden";
            }, 300);
        } else {
            clearTimeout(hideTimeout);
            notificationModule.style.visibility = "visible";
            notificationModule.classList.add("active");
            document.addEventListener("click", function (event) {
                if (!notificationModule.contains(event.target) && !notificationIcon.contains(event.target)) {
                    notificationModule.classList.remove("active");
                }
            });
        }
    });
}
</script>

<script>
function deleteNotification(event, id) {
    event.preventDefault();

    var xhr = new XMLHttpRequest();
    xhr.open('POST', '/notifications/delete/' + id, true);
    xhr.setRequestHeader('Content-Type', 'application/json');
    xhr.setRequestHeader('X-CSRF-TOKEN', document.querySelector('input[name="${_csrf.parameterName}"]').value);

    xhr.onload = function() {
        if (xhr.status === 200) {
            var element = document.getElementById('notification-' + id);
            if (element) {
                element.remove();
            }
        }
    };

    xhr.send();
}

window.addEventListener('DOMContentLoaded', function () {
    const unreadNotifications = document.querySelectorAll('.notification-container.unread');
    const notificationBadge = document.getElementById('notificationBadge');

    if (notificationBadge) {
        notificationBadge.style.display = unreadNotifications.length > 0 ? 'block' : 'none';
    }
});

function markAsRead(notificationId) {
    const notificationElement = document.getElementById('notification-' + notificationId);
    const notificationBadge = document.getElementById('notificationBadge');

    if (notificationElement) {
        notificationElement.classList.remove('unread');
    }

    const unreadNotifications = document.querySelectorAll('.notification-container.unread');
    if (notificationBadge && unreadNotifications.length === 0) {
        notificationBadge.style.display = 'none';
    }

    const xhr = new XMLHttpRequest();
    xhr.open('POST', '/notifications/markAsRead/' + notificationId, true);
    xhr.setRequestHeader('Content-Type', 'application/json');
    xhr.setRequestHeader('X-CSRF-TOKEN', document.querySelector('input[name="${_csrf.parameterName}"]').value);
    xhr.send();
}
</script>

<#if user.email??>
<script>
const plasticSaved = ${user.plasticSaved?string("0")};
const metalSaved = ${user.metalSaved?string("0")};
const glassSaved = ${user.glassSaved?string("0")};
const CO2Saved = ${user.CO2Saved?string("0")};

const totalSaved = plasticSaved + metalSaved + glassSaved + CO2Saved;
const percent = (val) => totalSaved > 0 ? Math.round((val / totalSaved) * 100) : 0;

const data = {
    labels: [''],
    datasets: [{
        label: 'Plastic',
        data: [percent(plasticSaved)],
        backgroundColor: 'rgba(255, 99, 132, 0.8)'
    }, {
        label: 'Metal',
        data: [percent(metalSaved)],
        backgroundColor: 'rgba(54, 162, 235, 0.8)'
    }, {
        label: 'Glass',
        data: [percent(glassSaved)],
        backgroundColor: 'rgba(255, 206, 86, 0.8)'
    }, {
        label: 'CO₂',
        data: [percent(CO2Saved)],
        backgroundColor: 'rgba(75, 192, 192, 0.8)'
    }]
};

const config = {
    type: 'bar',
    data: data,
    options: {
        indexAxis: 'y',
        plugins: {
            tooltip: {
                callbacks: {
                    label: function(context) {
                        return `<#noparse>${context.dataset.label}: ${context.raw}%</#noparse>`;
                    }
                },
                bodyFont: { size: 10 },
                padding: 10,
                maxWidth: 20,
                backgroundColor: 'rgba(0, 0, 0, 0.8)'
            },
            legend: { position: 'none' }
        },
        responsive: true,
        scales: {
            x: {
                stacked: true,
                max: 100,
                ticks: { callback: function(value) { return value + '%'; } }
            },
            y: {
                stacked: true,
                grid: { display: false }
            }
        }
    }
};

const chartCanvas = document.getElementById('userMaterialsChart');
if (chartCanvas) {
    new Chart(chartCanvas, config);
}
</script>
        </#if>

        </body>
        </html>