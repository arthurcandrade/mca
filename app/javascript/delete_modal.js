function showDeleteModal(fullPath, itemName) {
  document.getElementById('deleteMessage').textContent = `Tem certeza que deseja excluir ${itemName}?`;
  document.getElementById('deleteForm').action = fullPath;
  document.getElementById('deleteModal').classList.remove('hidden');
}

function hideDeleteModal() {
  document.getElementById('deleteModal').classList.add('hidden');
}

// Disponibilizar as funções globalmente
window.showDeleteModal = showDeleteModal;
window.hideDeleteModal = hideDeleteModal;