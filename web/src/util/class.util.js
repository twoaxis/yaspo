export function getDefaultClassId() {
    const selected = localStorage.getItem('selectedClass');
    if (selected && selected !== 'null' && selected !== 'undefined') {
        return selected;
    }
    return 'single';
}
