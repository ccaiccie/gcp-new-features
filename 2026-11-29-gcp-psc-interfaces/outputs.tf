output "lab_mode" {
  description = "Summary of which opt-in flags are active."
  value = {
    enable_network_attachment = var.enable_network_attachment
    enable_psc_interface      = var.enable_psc_interface
    billable_resources_active = var.enable_network_attachment || var.enable_psc_interface
  }
}

output "network_attachment_id" {
  description = "Self-link/ID of the consumer network attachment, if enabled."
  value       = var.enable_network_attachment ? google_compute_network_attachment.consumer_attachment[0].id : null
}

output "producer_vm_name" {
  description = "Name of the producer VM with the PSC interface, if enabled."
  value       = (var.enable_network_attachment && var.enable_psc_interface) ? google_compute_instance.producer_vm[0].name : null
}

output "psc_interface_consumer_ip" {
  description = "Internal IP assigned from the consumer subnet to the PSC interface, if enabled."
  value       = (var.enable_network_attachment && var.enable_psc_interface) ? google_compute_instance.producer_vm[0].network_interface[1].network_ip : null
}
