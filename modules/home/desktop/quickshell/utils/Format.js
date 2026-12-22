.pragma library

function temperature(value) {
    return value == null ? "—" : Math.round(value) + "°";
}

function timeLabel(seconds) {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor(seconds / 60) % 60;
    return (hours ? hours + ":" + String(minutes).padStart(2, "0") : minutes) + ":" + String(Math.floor(seconds % 60)).padStart(2, "0");
}
