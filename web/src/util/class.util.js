export function getDefaultClassId() {
    const path = window.location.pathname;
    const match = path.match(/\/(?:staff|student)\/classes\/([^/]+)/);
    if (match && match[1]) {
        return match[1];
    }
    
    return 'single';
}
